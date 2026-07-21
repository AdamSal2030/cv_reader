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
#  parsing_status       :integer          default("pending"), not null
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
  # Accepted upload types → human label.
  ACCEPTED_CONTENT_TYPES = {
    "application/pdf" => "PDF",
    "application/msword" => "DOC",
    "application/vnd.openxmlformats-officedocument.wordprocessingml.document" => "DOCX"
  }.freeze

  # Configurable max size (default 25 MB); override with CV_MAX_FILE_SIZE_MB.
  def self.max_file_size
    ENV.fetch("CV_MAX_FILE_SIZE_MB", "25").to_i.megabytes
  end

  belongs_to :candidate_profile

  has_one_attached :file

  enum :parsing_status, { pending: 0, processing: 1, completed: 2, failed: 3 }, prefix: true

  validate :acceptable_file
  before_save :capture_file_metadata

  private

  def acceptable_file
    unless file.attached?
      errors.add(:file, "is required")
      return
    end

    unless ACCEPTED_CONTENT_TYPES.key?(file.content_type)
      errors.add(:file, "must be a PDF, DOC, or DOCX file")
    end

    if file.byte_size > self.class.max_file_size
      errors.add(:file, "must be smaller than #{self.class.max_file_size / 1.megabyte} MB")
    end
  end

  def capture_file_metadata
    return unless file.attached?

    self.original_filename = file.filename.to_s
    self.content_type = file.content_type
    self.file_size = file.byte_size
  end
end
