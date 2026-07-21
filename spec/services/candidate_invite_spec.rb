require "rails_helper"

RSpec.describe CandidateInvite do
  it "creates a user + profile and emails an invitation" do
    result = nil
    expect do
      result = described_class.call(email: "new@example.com", attributes: { first_name: "Sam", city: "Utrecht" })
    end.to change(User, :count).by(1).and have_enqueued_mail(InvitationMailer, :invite)

    expect(result.created).to be(true)
    user = User.find_by(email_address: "new@example.com")
    expect(user.candidate_profile.first_name).to eq("Sam")
    expect(user.candidate_profile).to be_onboarding_status_reviewing
  end

  it "skips an email that already exists" do
    create(:user, email_address: "dup@example.com")
    result = described_class.call(email: "dup@example.com")
    expect(result.created).to be(false)
    expect(result.error).to match(/exists/i)
  end

  it "requires an email" do
    expect(described_class.call(email: "").created).to be(false)
  end
end
