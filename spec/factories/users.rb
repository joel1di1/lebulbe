FactoryBot.define do
  factory :user do
    sequence(:email) { |n| "user#{n}@example.com" }
    sequence(:username) { |n| "user#{n}" }
    password { "password123" }
    role { "user" }

    trait :creator do
      role { "creator" }
    end

    trait :admin do
      role { "admin" }
    end
  end
end
