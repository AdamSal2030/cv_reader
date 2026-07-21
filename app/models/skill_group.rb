# == Schema Information
#
# Table name: skill_groups
#
#  id         :bigint           not null, primary key
#  name       :string           not null
#  created_at :datetime         not null
#  updated_at :datetime         not null
#
# Indexes
#
#  index_skill_groups_on_name  (name) UNIQUE
#
class SkillGroup < ApplicationRecord
end
