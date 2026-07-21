require "rails_helper"

RSpec.describe "Candidate documents", type: :request do
  let(:user) { create(:user) }

  def cv_upload(content_type: "application/pdf")
    fixture_file_upload("sample_cv.pdf", content_type)
  end

  before { sign_in_as(user) }

  describe "GET /candidate_documents/new" do
    it "renders the upload form" do
      get new_candidate_document_path
      expect(response).to have_http_status(:ok)
      expect(response.body).to include("Upload your CV")
    end
  end

  describe "POST /candidate_documents" do
    it "stores the CV, enqueues parsing, and redirects to the processing page" do
      expect do
        post candidate_documents_path, params: { consent: "1", candidate_document: { file: cv_upload } }
      end.to change(CandidateDocument, :count).by(1)
        .and have_enqueued_job(ParseCandidateCvJob)

      expect(response).to redirect_to(candidate_document_path(CandidateDocument.last))
      expect(user.candidate_profile.consent).to be(true)
    end

    it "rejects an upload without consent" do
      expect do
        post candidate_documents_path, params: { candidate_document: { file: cv_upload } }
      end.not_to change(CandidateDocument, :count)
      expect(response).to have_http_status(422)
    end

    it "rejects an unsupported file type" do
      bad_file = fixture_file_upload("not_a_cv.txt", "text/plain")
      expect do
        post candidate_documents_path, params: { consent: "1", candidate_document: { file: bad_file } }
      end.not_to change(CandidateDocument, :count)
      expect(response).to have_http_status(422)
    end
  end

  describe "GET /candidate_documents/:id" do
    it "shows the processing state while parsing" do
      profile = user.create_candidate_profile!
      document = profile.candidate_documents.create!(
        file: cv_upload, parsing_status: :processing
      )
      get candidate_document_path(document)
      expect(response.body).to include("Analyzing")
    end
  end
end
