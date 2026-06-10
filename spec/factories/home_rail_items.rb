FactoryBot.define do
  factory :home_rail_item do
    home_rail
    association :item, factory: :content
    position { 0 }
  end
end
