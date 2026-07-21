module Cv
  # Maps an extracted CV hash onto a candidate profile: scalar fields, child
  # records (education / work experience), skills and languages, plus the
  # per-field extraction_metadata that drives the "Extracted / Missing" labels.
  class ProfileMapper
    PERSONAL_FIELDS = %i[first_name last_name email phone city country].freeze
    LEVELS = %w[mbo hbo bachelor master doctor course].freeze
    BIG_STATUS_MAP = {
      "big_registered" => "big_registered", "registered" => "big_registered",
      "in_progress" => "big_in_progress", "under_supervision" => "big_under_supervision",
      "not_applicable" => "big_not_applicable"
    }.freeze

    def self.call(profile, data)
      new(profile, data).call
    end

    def initialize(profile, data)
      @profile = profile
      @data = data.to_h.with_indifferent_access
      @metadata = {}
    end

    def call
      ActiveRecord::Base.transaction do
        reset_extracted_records
        map_personal
        map_job_function
        map_big_registration
        map_summary
        map_languages
        map_educations
        map_work_experiences
        map_skills
        @profile.extraction_metadata = @metadata
        @profile.save!
      end
      @profile
    end

    private

    # Re-parsing replaces previously extracted records rather than duplicating them.
    def reset_extracted_records
      @profile.educations.destroy_all
      @profile.work_experiences.destroy_all
      @profile.candidate_skills.destroy_all
      @profile.candidate_languages.destroy_all
    end

    def map_personal
      PERSONAL_FIELDS.each do |field|
        value = @data[field].presence
        @profile[field] = value if value
        @metadata[field] = value ? "extracted" : "missing"
      end

      years = @data[:years_experience]
      @profile.years_experience = years.to_i if years.present?
      @metadata[:years_experience] = years.present? ? "extracted" : "missing"
    end

    def map_job_function
      job_function = JobFunction.find_by(key: @data[:suggested_job_function].to_s)
      @profile.job_function = job_function if job_function
      # Uncertain: the model guesses this, so always flag it for the candidate to confirm.
      @metadata[:job_function] = job_function ? "please_check" : "missing"
    end

    def map_big_registration
      number = @data[:big_number].presence
      @profile.big_number = number if number
      @metadata[:big_number] = number ? "extracted" : "missing"

      status = BIG_STATUS_MAP[@data[:big_status].to_s.downcase.strip]
      @profile.big_registration_status = status if status
    end

    def map_summary
      summary = @data[:professional_summary].presence
      @profile.professional_summary = summary if summary
      @metadata[:professional_summary] = summary ? "extracted" : "missing"
    end

    def map_languages
      Array(@data[:languages]).each do |entry|
        name, level = language_parts(entry)
        next if name.blank?

        language = Language.find_or_create_by!(name: name.titleize)
        @profile.candidate_languages.find_or_create_by!(language: language) do |cl|
          cl.level = level.presence
        end
      end
    end

    def map_educations
      Array(@data[:educations]).each do |entry|
        edu = entry.to_h.with_indifferent_access
        @profile.educations.create!(
          institution: edu[:institution].presence,
          study: edu[:study].presence,
          city_country: edu[:city_country].presence,
          level: normalize_level(edu[:level]),
          start_date: parse_date(edu[:start_date]),
          end_date: parse_date(edu[:end_date])
        )
      end
    end

    def map_work_experiences
      Array(@data[:work_experiences]).each do |entry|
        exp = entry.to_h.with_indifferent_access
        @profile.work_experiences.create!(
          job_title: exp[:job_title].presence,
          company_name: exp[:company_name].presence,
          responsibilities: exp[:responsibilities].presence,
          start_date: parse_date(exp[:start_date]),
          end_date: parse_date(exp[:end_date]),
          current_job: exp[:current_job] ? true : false
        )
      end
    end

    def map_skills
      Array(@data[:skills]).each do |raw|
        name = raw.to_s.strip
        next if name.blank?

        skill = Skill.where("LOWER(name) = ?", name.downcase).first
        if skill
          @profile.candidate_skills.find_or_create_by!(skill: skill) { |cs| cs.source = :extracted }
        else
          # Unknown skill kept as a free-text suggestion for recruiter review (§3.6).
          @profile.candidate_skills.find_or_create_by!(custom_name: name) { |cs| cs.source = :extracted }
        end
      end
    end

    def language_parts(entry)
      if entry.is_a?(Hash)
        hash = entry.to_h.with_indifferent_access
        [ hash[:name].to_s.strip, hash[:level] ]
      else
        [ entry.to_s.strip, nil ]
      end
    end

    def normalize_level(value)
      normalized = value.to_s.downcase.strip
      LEVELS.include?(normalized) ? normalized : nil
    end

    def parse_date(value)
      return nil if value.blank?

      case value.to_s.strip
      when /\A\d{4}\z/ then Date.new(value.to_i, 1, 1)
      when /\A\d{4}-\d{2}\z/ then Date.strptime(value, "%Y-%m")
      else Date.parse(value)
      end
    rescue ArgumentError, Date::Error
      nil
    end
  end
end
