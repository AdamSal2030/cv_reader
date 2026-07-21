require "rails_helper"

# == Schema Information
#
# Table name: users
#
#  id              :bigint           not null, primary key
#  admin           :boolean          default(FALSE), not null
#  email_address   :string           not null
#  password_digest :string           not null
#  created_at      :datetime         not null
#  updated_at      :datetime         not null
#
# Indexes
#
#  index_users_on_email_address  (email_address) UNIQUE
#
RSpec.describe User, type: :model do
  subject { build(:user) }

  it "has a valid factory" do
    expect(subject).to be_valid
  end

  describe "validations" do
    it { is_expected.to validate_presence_of(:email_address) }
    it { is_expected.to allow_value("me@example.com").for(:email_address) }
    it { is_expected.not_to allow_value("not-an-email").for(:email_address) }

    it "requires a unique email address" do
      create(:user, email_address: "dup@example.com")
      expect(build(:user, email_address: "dup@example.com")).not_to be_valid
    end

    it "requires a password of at least 8 characters" do
      expect(build(:user, password: "short")).not_to be_valid
    end
  end

  describe "associations" do
    it { is_expected.to have_many(:sessions).dependent(:destroy) }
    it { is_expected.to have_one(:candidate_profile).dependent(:destroy) }
  end
end
