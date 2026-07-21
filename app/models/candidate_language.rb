# == Schema Information
#
# Table name: candidate_languages
#
#  id                   :bigint           not null, primary key
#  level                :string
#  created_at           :datetime         not null
#  updated_at           :datetime         not null
#  candidate_profile_id :bigint           not null
#  language_id          :bigint           not null
#
# Indexes
#
#  idx_on_candidate_profile_id_language_id_e7df01ffda  (candidate_profile_id,language_id) UNIQUE
#  index_candidate_languages_on_candidate_profile_id   (candidate_profile_id)
#  index_candidate_languages_on_language_id            (language_id)
#
# Foreign Keys
#
#  fk_rails_...  (candidate_profile_id => candidate_profiles.id)
#  fk_rails_...  (language_id => languages.id)
#
class CandidateLanguage < ApplicationRecord
  belongs_to :candidate_profile
  belongs_to :language
end
