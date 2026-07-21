require "rails_helper"

RSpec.describe "Admin area", type: :request do
  let(:admin) { create(:user, :admin) }
  let(:candidate_user) { create(:user) }
  let!(:profile) do
    candidate_user.create_candidate_profile!(first_name: "Anke", city: "Utrecht", onboarding_status: :reviewing)
  end

  context "as a non-admin candidate" do
    before { sign_in_as(candidate_user) }

    it "is redirected away from the admin area" do
      get admin_candidates_path
      expect(response).to redirect_to(root_path)
    end
  end

  context "as an admin" do
    before { sign_in_as(admin) }

    it "lists candidates" do
      get admin_candidates_path
      expect(response).to have_http_status(:ok)
      expect(response.body).to include("Anke")
    end

    it "filters candidates by search term" do
      get admin_candidates_path(q: "Utrecht")
      expect(response.body).to include("Anke")
    end

    it "shows a candidate's full profile" do
      get admin_candidate_path(profile)
      expect(response).to have_http_status(:ok)
    end

    it "shows the skills overview" do
      get admin_skills_path
      expect(response).to have_http_status(:ok)
    end

    it "invites a candidate manually" do
      expect do
        post admin_candidates_path, params: { email: "invitee@example.com", first_name: "Sam" }
      end.to change(User, :count).by(1).and have_enqueued_mail(InvitationMailer, :invite)
      expect(response).to redirect_to(admin_candidates_path)
    end

    it "imports candidates from a CSV" do
      file = fixture_file_upload("candidates.csv", "text/csv")
      expect do
        post admin_candidate_import_path, params: { file: file }
      end.to change(User, :count).by(2)
      expect(response).to redirect_to(admin_candidates_path)
    end
  end
end
