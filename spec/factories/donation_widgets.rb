FactoryBot.define do
  factory :donation_widget do
    creation
    label { "Soutenir sur #{Faker::Company.name}" }
    url { Faker::Internet.url }
    position { 0 }
  end
end
