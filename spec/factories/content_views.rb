FactoryBot.define do
  factory :content_view do
    content
    user

    trait :anonymous do
      user { nil }
    end
  end
end
