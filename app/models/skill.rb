# == Schema Information
#
# Table name: skills
#
#  id             :bigint           not null, primary key
#  name           :string           not null
#  created_at     :datetime         not null
#  updated_at     :datetime         not null
#  skill_group_id :bigint           not null
#
# Indexes
#
#  index_skills_on_skill_group_id           (skill_group_id)
#  index_skills_on_skill_group_id_and_name  (skill_group_id,name) UNIQUE
#
# Foreign Keys
#
#  fk_rails_...  (skill_group_id => skill_groups.id)
#
class Skill < ApplicationRecord
  belongs_to :skill_group
  has_many :candidate_skills, dependent: :restrict_with_error

  validates :name, presence: true, uniqueness: { scope: :skill_group_id }
end
