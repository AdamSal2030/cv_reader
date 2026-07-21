FactoryBot.define do
  factory :skill_group do
    sequence(:name) { |n| "Skill Group #{n}" }
  end
end
