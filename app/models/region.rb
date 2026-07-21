# == Schema Information
#
# Table name: regions
#
#  id         :bigint           not null, primary key
#  name       :string           not null
#  created_at :datetime         not null
#  updated_at :datetime         not null
#
# Indexes
#
#  index_regions_on_name  (name) UNIQUE
#
class Region < ApplicationRecord
  has_many :candidate_regions, dependent: :restrict_with_error

  validates :name, presence: true, uniqueness: true
end
