FactoryBot.define do
  factory :creation do
    association :user, :creator
    sequence(:title) { |n| "#{Faker::Company.name} #{n}" }
    description { Faker::Lorem.paragraph }
    published_at { Time.current }
    primary_color { "#2f6f4f" }
    secondary_color { "#f5f5f0" }
  end
end
