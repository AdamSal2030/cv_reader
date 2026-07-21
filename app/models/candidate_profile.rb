# == Schema Information
#
# Table name: candidate_profiles
#
#  id                      :bigint           not null, primary key
#  available_days          :string           default([]), not null, is an Array
#  available_from          :date
#  average_daily_revenue   :decimal(10, 2)
#  big_number              :string
#  big_registration_status :integer
#  city                    :string
#  consent                 :boolean          default(FALSE), not null
#  country                 :string
#  desired_percentage      :integer
#  desired_salary          :decimal(10, 2)
#  email                   :string
#  extraction_metadata     :jsonb            not null
#  first_name              :string
#  internal_notes          :text
#  last_name               :string
#  max_travel_time         :integer
#  motivation              :text
#  notice_period           :string
#  onboarding_status       :integer          default("uploading"), not null
#  phone                   :string
#  professional_summary    :text
#  reason_for_looking      :text
#  search_status           :integer
#  transport_types         :string           default([]), not null, is an Array
#  years_experience        :integer
#  created_at              :datetime         not null
#  updated_at              :datetime         not null
#  job_function_id         :bigint
#  user_id                 :bigint           not null
#
# Indexes
#
#  index_candidate_profiles_on_job_function_id  (job_function_id)
#  index_candidate_profiles_on_user_id          (user_id) UNIQUE
#
# Foreign Keys
#
#  fk_rails_...  (job_function_id => job_functions.id)
#  fk_rails_...  (user_id => users.id)
#
class CandidateProfile < ApplicationRecord
  belongs_to :user
  belongs_to :job_function, optional: true # may be unknown during onboarding

  has_many :candidate_documents, dependent: :destroy
  has_many :educations, dependent: :destroy
  has_many :work_experiences, dependent: :destroy

  has_many :candidate_skills, dependent: :destroy
  has_many :skills, through: :candidate_skills
  has_many :candidate_languages, dependent: :destroy
  has_many :languages, through: :candidate_languages
  has_many :candidate_regions, dependent: :destroy
  has_many :regions, through: :candidate_regions
  has_many :candidate_employment_types, dependent: :destroy
  has_many :employment_types, through: :candidate_employment_types

  accepts_nested_attributes_for :educations, :work_experiences, allow_destroy: true

  enum :search_status, { active: 0, passive: 1, inactive: 2 }, prefix: true
  enum :big_registration_status,
       { big_registered: 0, big_in_progress: 1, big_under_supervision: 2, big_not_applicable: 3 },
       prefix: true
  enum :onboarding_status, { uploading: 0, parsing: 1, reviewing: 2, completed: 3 }, prefix: true

  REQUIRED_ON_COMPLETION = {
    first_name: "First name", last_name: "Last name", email: "Email",
    phone: "Phone number", city: "City", max_travel_time: "Maximum travel time",
    years_experience: "Years of experience"
  }.freeze

  # Business "required field" rules (§8) run only when the candidate submits the
  # final profile, so the parser can persist partial data during onboarding.
  validates :job_function, presence: true, if: :onboarding_status_completed?
  validate :required_fields_present, if: :onboarding_status_completed?

  def display_name
    [ first_name, last_name ].compact_blank.join(" ").presence || email.presence || "Candidate ##{id}"
  end

  private

  def required_fields_present
    REQUIRED_ON_COMPLETION.each do |field, label|
      errors.add(:base, "#{label} is required") if self[field].blank?
    end
    errors.add(:base, "Select at least one preferred region") if regions.empty?
    errors.add(:base, "Select at least one employment type") if employment_types.empty?
    errors.add(:base, "Select at least one available working day") if available_days.compact_blank.empty?
  end
end
