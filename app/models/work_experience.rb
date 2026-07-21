# == Schema Information
#
# Table name: work_experiences
#
#  id                   :bigint           not null, primary key
#  company_name         :string
#  current_job          :boolean          default(FALSE), not null
#  end_date             :date
#  job_title            :string
#  responsibilities     :text
#  start_date           :date
#  created_at           :datetime         not null
#  updated_at           :datetime         not null
#  candidate_profile_id :bigint           not null
#
# Indexes
#
#  index_work_experiences_on_candidate_profile_id  (candidate_profile_id)
#
# Foreign Keys
#
#  fk_rails_...  (candidate_profile_id => candidate_profiles.id)
#
class WorkExperience < ApplicationRecord
  belongs_to :candidate_profile
end
