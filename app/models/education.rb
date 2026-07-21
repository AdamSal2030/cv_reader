# == Schema Information
#
# Table name: educations
#
#  id                   :bigint           not null, primary key
#  city_country         :string
#  end_date             :date
#  institution          :string
#  level                :integer
#  start_date           :date
#  study                :string
#  created_at           :datetime         not null
#  updated_at           :datetime         not null
#  candidate_profile_id :bigint           not null
#
# Indexes
#
#  index_educations_on_candidate_profile_id  (candidate_profile_id)
#
# Foreign Keys
#
#  fk_rails_...  (candidate_profile_id => candidate_profiles.id)
#
class Education < ApplicationRecord
  belongs_to :candidate_profile

  enum :level, { mbo: 0, hbo: 1, bachelor: 2, master: 3, doctor: 4, course: 5 }, prefix: true
end
