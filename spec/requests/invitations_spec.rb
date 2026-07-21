require "rails_helper"

RSpec.describe "Invitations", type: :request do
  let(:user) do
    u = User.create!(email_address: "invited@example.com", password: SecureRandom.hex(12))
    u.create_candidate_profile!(onboarding_status: :reviewing)
    u
  end

  it "renders the set-password page for a valid token" do
    get edit_invitation_path(user.generate_token_for(:invitation))
    expect(response).to have_http_status(:ok)
    expect(response.body).to include("Set your password")
  end

  it "sets the password and signs the candidate in" do
    patch invitation_path(user.generate_token_for(:invitation)),
          params: { password: "newpassword1", password_confirmation: "newpassword1" }
    expect(response).to redirect_to(edit_candidate_profile_path)
  end

  it "rejects an invalid or expired token" do
    get edit_invitation_path("bogus-token")
    expect(response).to redirect_to(new_session_path)
  end
end
