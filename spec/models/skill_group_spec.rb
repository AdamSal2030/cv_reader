require "rails_helper"

RSpec.describe SkillGroup, type: :model do
  subject { build(:skill_group) }

  it "has a valid factory" do
    expect(subject).to be_valid
  end

  describe "validations" do
    it { is_expected.to validate_presence_of(:name) }
    it { is_expected.to validate_uniqueness_of(:name) }
  end

  describe "associations" do
    it { is_expected.to have_many(:skills).dependent(:restrict_with_error) }
    it { is_expected.to have_many(:job_functions).dependent(:restrict_with_error) }
  end
end
