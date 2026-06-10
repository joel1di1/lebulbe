FactoryBot.define do
  factory :social_link do
    creation
    kind { "website" }
    label { Faker::Company.name }
    url { Faker::Internet.url }
    position { 0 }
  end
end
