module Cv
  # Extracts plain text from an uploaded CV. Supports PDF and DOCX; legacy DOC
  # (and anything else) is unsupported and routes the candidate to manual entry.
  class TextExtractor
    PDF_TYPE = "application/pdf".freeze
    DOCX_TYPE = "application/vnd.openxmlformats-officedocument.wordprocessingml.document".freeze

    def self.call(document)
      new(document).call
    end

    def initialize(document)
      @document = document
    end

    def call
      @document.file.open do |file|
        case @document.content_type
        when PDF_TYPE  then extract_pdf(file)
        when DOCX_TYPE then extract_docx(file)
        else raise UnsupportedFormat, "Cannot extract text from #{@document.content_type}"
        end
      end
    end

    private

    def extract_pdf(file)
      text = PDF::Reader.new(file).pages.map(&:text).join("\n").strip
      raise ExtractionError, "No readable text found in the PDF" if text.blank?

      text
    rescue PDF::Reader::MalformedPDFError, PDF::Reader::UnsupportedFeatureError => e
      raise ExtractionError, e.message
    end

    def extract_docx(file)
      text = Docx::Document.open(file.path).paragraphs.map(&:text).join("\n").strip
      raise ExtractionError, "No readable text found in the DOCX" if text.blank?

      text
    rescue StandardError => e
      raise ExtractionError, e.message
    end
  end
end
