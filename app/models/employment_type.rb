# == Schema Information
#
# Table name: employment_types
#
#  id         :bigint           not null, primary key
#  key        :string           not null
#  name       :string           not null
#  created_at :datetime         not null
#  updated_at :datetime         not null
#
# Indexes
#
#  index_employment_types_on_key  (key) UNIQUE
#
class EmploymentType < ApplicationRecord
  has_many :candidate_employment_types, dependent: :restrict_with_error

  validates :name, presence: true
  validates :key, presence: true, uniqueness: true
end
