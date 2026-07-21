FactoryBot.define do
  factory :employment_type do
    sequence(:name) { |n| "Employment Type #{n}" }
    sequence(:key) { |n| "employment_type_#{n}" }
  end
end
