class ParseCandidateCvJob < ApplicationJob
  queue_as :default

  def perform(document_id)
    document = CandidateDocument.find_by(id: document_id)
    return unless document

    document.update!(parsing_status: :processing)

    text = Cv::TextExtractor.call(document)
    data = Cv::Extractor.call(text)
    Cv::ProfileMapper.call(document.candidate_profile, data)

    document.update!(parsing_status: :completed, parsed_at: Time.current, raw_extraction: data)
    document.candidate_profile.update!(onboarding_status: :reviewing)
  rescue Cv::Error => e
    fail_parse(document, e, level: :warn)
  rescue StandardError => e
    fail_parse(document, e, level: :error)
  end

  private

  # A failed parse is not a dead end — mark it and let the candidate fill in the
  # profile manually.
  def fail_parse(document, error, level:)
    Rails.logger.public_send(level, "CV parse failed for document #{document&.id}: #{error.class} - #{error.message}")
    document&.update!(parsing_status: :failed, parse_error: error.message)
    document&.candidate_profile&.update!(onboarding_status: :reviewing)
  end
end
