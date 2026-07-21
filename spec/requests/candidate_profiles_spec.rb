require "rails_helper"

RSpec.describe "Candidate profile review", type: :request do
  let(:user) { create(:user) }

  before { sign_in_as(user) }

  it "renders the review form" do
    get edit_candidate_profile_path
    expect(response).to have_http_status(:ok)
    expect(response.body).to include("Review &amp; complete your profile")
  end

  it "saves progress without requiring every field" do
    patch candidate_profile_path, params: { candidate_profile: { first_name: "Sam", city: "Utrecht" } }
    expect(response).to redirect_to(edit_candidate_profile_path)
    expect(user.candidate_profile.first_name).to eq("Sam")
    expect(user.candidate_profile).not_to be_onboarding_status_completed
  end

  it "blocks completion when required fields are missing" do
    patch candidate_profile_path, params: { complete: "1", candidate_profile: { first_name: "Sam" } }
    expect(response).to have_http_status(422)
    expect(user.candidate_profile).not_to be_onboarding_status_completed
  end

  it "completes when all required fields are present" do
    job_function = create(:job_function)
    region = create(:region)
    employment_type = create(:employment_type)

    patch candidate_profile_path, params: {
      complete: "1",
      candidate_profile: {
        first_name: "Sam", last_name: "Klein", email: "sam@example.com", phone: "+31 6 12345678",
        city: "Utrecht", max_travel_time: 30, years_experience: 5,
        job_function_id: job_function.id, region_ids: [ region.id ],
        employment_type_ids: [ employment_type.id ], available_days: [ "monday" ]
      }
    }

    expect(response).to redirect_to(edit_candidate_profile_path)
    expect(user.candidate_profile.reload).to be_onboarding_status_completed
  end
end
