require "rails_helper"

RSpec.describe Cv::ProfileMapper do
  let(:profile) { create(:candidate_profile) }
  let!(:skill_group) { SkillGroup.create!(name: "Dental hygienist") }
  let!(:job_function) do
    JobFunction.create!(name: "Dental hygienist", key: "dental_hygienist", skill_group: skill_group)
  end

  before do
    Skill.create!(name: "Periodontology", skill_group: skill_group)
    Skill.create!(name: "Scaling", skill_group: skill_group)
  end

  let(:data) do
    {
      "first_name" => "Anke", "last_name" => "de Vries", "email" => "anke@example.com",
      "phone" => "+31 6 1234 5678", "city" => "Utrecht", "country" => "Netherlands",
      "years_experience" => 8, "suggested_job_function" => "dental_hygienist",
      "big_number" => "12345678901", "big_status" => "big_registered",
      "professional_summary" => "Experienced hygienist.",
      "languages" => [ { "name" => "Dutch", "level" => "native" }, { "name" => "English", "level" => "C1" } ],
      "educations" => [ { "institution" => "Hogeschool Utrecht", "study" => "Mondzorgkunde",
                         "level" => "hbo", "start_date" => "2012", "end_date" => "2016" } ],
      "work_experiences" => [ { "job_title" => "Hygienist", "company_name" => "SmileClinic",
                               "start_date" => "2016-09", "current_job" => true } ],
      "skills" => [ "Periodontology", "Scaling", "Some Unknown Skill" ]
    }
  end

  before { described_class.call(profile, data) }

  it "maps personal fields" do
    expect(profile.first_name).to eq("Anke")
    expect(profile.city).to eq("Utrecht")
    expect(profile.years_experience).to eq(8)
  end

  it "matches the job function by key and flags it for review" do
    expect(profile.job_function).to eq(job_function)
    expect(profile.extraction_metadata["job_function"]).to eq("please_check")
  end

  it "maps BIG registration" do
    expect(profile.big_number).to eq("12345678901")
    expect(profile.big_registration_status).to eq("big_registered")
  end

  it "creates education records with parsed partial dates" do
    education = profile.educations.first
    expect(education.level).to eq("hbo")
    expect(education.start_date).to eq(Date.new(2012, 1, 1))
  end

  it "creates work experience records" do
    experience = profile.work_experiences.first
    expect(experience.current_job).to be(true)
    expect(experience.start_date).to eq(Date.new(2016, 9, 1))
  end

  it "matches known skills and keeps unknown ones as custom entries" do
    expect(profile.skills.pluck(:name)).to contain_exactly("Periodontology", "Scaling")
    expect(profile.candidate_skills.where(skill_id: nil).pluck(:custom_name)).to eq([ "Some Unknown Skill" ])
  end

  it "maps languages with levels" do
    expect(profile.candidate_languages.count).to eq(2)
  end

  it "records per-field extraction metadata" do
    expect(profile.extraction_metadata["first_name"]).to eq("extracted")
    expect(profile.extraction_metadata["email"]).to eq("extracted")
  end

  it "replaces extracted records on re-parse instead of duplicating" do
    described_class.call(profile, data)
    expect(profile.reload.educations.count).to eq(1)
    expect(profile.work_experiences.count).to eq(1)
  end
end
