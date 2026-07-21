FactoryBot.define do
  factory :user do
    sequence(:email_address) { |n| "candidate#{n}@example.com" }
    password { "password123" }
  end
end
