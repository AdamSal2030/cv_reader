class ParseCandidateCvJob < ApplicationJob
  queue_as :default

  def perform(document_id)
    document = CandidateDocument.find_by(id: document_id)
    return unless document

    document.update!(parsing_status: :processing)

    # TODO (Module 3): extract text from the file, call the LLM, and map the
    # structured result onto the candidate profile (+ extraction_metadata).
    # For now this stub just marks parsing complete so the two-step flow works.
    document.update!(parsing_status: :completed, parsed_at: Time.current)
    document.candidate_profile.update!(onboarding_status: :reviewing)
  end
end
