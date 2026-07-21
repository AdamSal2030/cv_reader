module Cv
  # Sends CV text to Claude (via RubyLLM) and returns a structured Hash matching
  # the profile fields. Uses schema-enforced structured output, so the model
  # cannot return malformed JSON. Never invents data — missing values are empty.
  #
  # Anthropic caps schemas at 16 union-typed (nullable) parameters, so fields are
  # plain-required with "" / [] for "not present" rather than nullable. The mapper
  # treats "" as blank, so the semantics are identical.
  class Extractor
    LEVELS = %w[mbo hbo bachelor master doctor course].freeze
    BIG_STATUSES = %w[big_registered in_progress under_supervision not_applicable].freeze

    # Model is configurable; defaults to the cheap, capable Haiku tier.
    def self.model
      ENV.fetch("CV_PARSER_MODEL", "claude-haiku-4-5")
    end

    def self.call(text)
      new(text).call
    end

    def initialize(text)
      @text = text
    end

    def call
      if RubyLLM.config.anthropic_api_key.blank?
        raise ExtractionError, "ANTHROPIC_API_KEY is not configured"
      end

      chat = RubyLLM.chat(model: self.class.model, provider: :anthropic, assume_model_exists: true)
      response = chat.with_schema(build_schema).with_instructions(system_prompt).ask(user_prompt)
      normalize(response.content)
    rescue RubyLLM::Error => e
      raise ExtractionError, e.message
    end

    private

    def user_prompt
      "Extract the candidate data from this CV:\n\n#{@text}"
    end

    def system_prompt
      <<~PROMPT
        You extract structured data from dental-sector CVs (Dutch or English) for a
        recruitment platform. The response format is enforced by a schema.

        Rules:
        - Never invent information. For any text value not present in the CV, use an
          empty string "". Use an empty array for lists with nothing to report. Use
          null only for years_experience when it is unknown.
        - Dates: "YYYY-MM-DD", "YYYY-MM", or "YYYY" — whatever the CV supports.
        - Keep multiple jobs and education records as separate array items.
        - suggested_job_function: pick the closest key from the reference below, or ""
          if none clearly applies.

        Job function reference (key => label):
        #{job_function_reference}
      PROMPT
    end

    # Built at runtime so the job-function enum reflects the DB. Enums include ""
    # so "not present" stays valid without adding a nullable union.
    def build_schema
      job_functions = job_function_keys + [ "" ]
      levels = LEVELS + [ "" ]
      big_statuses = BIG_STATUSES + [ "" ]

      RubyLLM::Schema.create do
        string :first_name
        string :last_name
        string :email
        string :phone
        string :city
        string :country
        optional(:years_experience) { integer }
        string :current_job_title
        string :suggested_job_function, enum: job_functions
        string :big_number
        string :big_status, enum: big_statuses
        string :professional_summary

        array :languages do
          object do
            string :name
            string :level
          end
        end

        array :educations do
          object do
            string :institution
            string :study
            string :city_country
            string :level, enum: levels
            string :start_date
            string :end_date
          end
        end

        array :work_experiences do
          object do
            string :job_title
            string :company_name
            string :responsibilities
            string :start_date
            string :end_date
            boolean :current_job
          end
        end

        array :skills, of: :string
      end
    end

    def job_function_keys
      JobFunction.order(:name).pluck(:key)
    end

    def job_function_reference
      JobFunction.order(:name).map { |jf| "  #{jf.key} => #{jf.name}" }.join("\n")
    end

    # Structured output returns a parsed Hash; fall back to parsing text defensively.
    def normalize(content)
      return content.deep_stringify_keys if content.is_a?(Hash)

      JSON.parse(content.to_s)
    rescue JSON::ParserError
      block = content.to_s[/\{.*\}/m]
      raise ExtractionError, "Could not parse the model response as JSON" if block.nil?

      JSON.parse(block)
    end
  end
end
