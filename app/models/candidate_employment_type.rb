# == Schema Information
#
# Table name: candidate_employment_types
#
#  id                   :bigint           not null, primary key
#  created_at           :datetime         not null
#  updated_at           :datetime         not null
#  candidate_profile_id :bigint           not null
#  employment_type_id   :bigint           not null
#
# Indexes
#
#  idx_on_candidate_profile_id_employment_type_id_6daa35bc22  (candidate_profile_id,employment_type_id) UNIQUE
#  index_candidate_employment_types_on_candidate_profile_id   (candidate_profile_id)
#  index_candidate_employment_types_on_employment_type_id     (employment_type_id)
#
# Foreign Keys
#
#  fk_rails_...  (candidate_profile_id => candidate_profiles.id)
#  fk_rails_...  (employment_type_id => employment_types.id)
#
class CandidateEmploymentType < ApplicationRecord
  belongs_to :candidate_profile
  belongs_to :employment_type
end
