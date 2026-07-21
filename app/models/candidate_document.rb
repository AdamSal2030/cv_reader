# == Schema Information
#
# Table name: candidate_documents
#
#  id                   :bigint           not null, primary key
#  content_type         :string
#  document_type        :string           default("cv"), not null
#  file_size            :bigint
#  original_filename    :string
#  parse_error          :text
#  parsed_at            :datetime
#  parsing_status       :integer          default(0), not null
#  raw_extraction       :jsonb            not null
#  created_at           :datetime         not null
#  updated_at           :datetime         not null
#  candidate_profile_id :bigint           not null
#
# Indexes
#
#  index_candidate_documents_on_candidate_profile_id  (candidate_profile_id)
#
# Foreign Keys
#
#  fk_rails_...  (candidate_profile_id => candidate_profiles.id)
#
class CandidateDocument < ApplicationRecord
  belongs_to :candidate_profile

  has_one_attached :file

  enum :parsing_status, { pending: 0, processing: 1, completed: 2, failed: 3 }, prefix: true

  # File type/size validation lives in the CV-upload module (max size is configurable there).
end
