FactoryBot.define do
  factory :job_function do
    sequence(:name) { |n| "Job Function #{n}" }
    sequence(:key) { |n| "job_function_#{n}" }
    association :skill_group
  end
end
