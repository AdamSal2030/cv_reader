# == Schema Information
#
# Table name: candidate_regions
#
#  id                   :bigint           not null, primary key
#  created_at           :datetime         not null
#  updated_at           :datetime         not null
#  candidate_profile_id :bigint           not null
#  region_id            :bigint           not null
#
# Indexes
#
#  index_candidate_regions_on_candidate_profile_id                (candidate_profile_id)
#  index_candidate_regions_on_candidate_profile_id_and_region_id  (candidate_profile_id,region_id) UNIQUE
#  index_candidate_regions_on_region_id                           (region_id)
#
# Foreign Keys
#
#  fk_rails_...  (candidate_profile_id => candidate_profiles.id)
#  fk_rails_...  (region_id => regions.id)
#
class CandidateRegion < ApplicationRecord
  belongs_to :candidate_profile
  belongs_to :region
end
