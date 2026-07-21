# == Schema Information
#
# Table name: job_functions
#
#  id             :bigint           not null, primary key
#  clinical       :boolean          default(FALSE), not null
#  key            :string           not null
#  name           :string           not null
#  requires_big   :boolean          default(FALSE), not null
#  created_at     :datetime         not null
#  updated_at     :datetime         not null
#  skill_group_id :bigint           not null
#
# Indexes
#
#  index_job_functions_on_key             (key) UNIQUE
#  index_job_functions_on_skill_group_id  (skill_group_id)
#
# Foreign Keys
#
#  fk_rails_...  (skill_group_id => skill_groups.id)
#
class JobFunction < ApplicationRecord
  belongs_to :skill_group
  has_many :candidate_profiles, dependent: :restrict_with_error

  validates :name, presence: true
  validates :key, presence: true, uniqueness: true
end
