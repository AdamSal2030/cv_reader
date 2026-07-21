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
end
