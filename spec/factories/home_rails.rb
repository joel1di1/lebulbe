FactoryBot.define do
  factory :home_rail do
    sequence(:title) { |n| "Rail #{n}" }
    position { 0 }
    published { true }
  end
end
