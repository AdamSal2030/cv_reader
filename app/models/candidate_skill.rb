# == Schema Information
#
# Table name: candidate_skills
#
#  id                   :bigint           not null, primary key
#  custom_name          :string
#  source               :integer          default("extracted"), not null
#  created_at           :datetime         not null
#  updated_at           :datetime         not null
#  candidate_profile_id :bigint           not null
#  skill_id             :bigint
#
# Indexes
#
#  index_candidate_skills_on_candidate_profile_id               (candidate_profile_id)
#  index_candidate_skills_on_candidate_profile_id_and_skill_id  (candidate_profile_id,skill_id) UNIQUE
#  index_candidate_skills_on_skill_id                           (skill_id)
#
# Foreign Keys
#
#  fk_rails_...  (candidate_profile_id => candidate_profiles.id)
#  fk_rails_...  (skill_id => skills.id)
#
class CandidateSkill < ApplicationRecord
  belongs_to :candidate_profile
  belongs_to :skill, optional: true # null when it's an unknown skill (see custom_name)

  # Whether the skill came from the CV parser or was added by the candidate.
  enum :source, { extracted: 0, manual: 1 }, prefix: true

  # A row must point to either a known skill or carry a free-text custom name.
  validate :skill_or_custom_name_present

  private

  def skill_or_custom_name_present
    return if skill_id.present? || custom_name.present?

    errors.add(:base, "must reference a skill or provide a custom name")
  end
end
