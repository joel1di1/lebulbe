FactoryBot.define do
  factory :thematique do
    sequence(:name) { |n| "Thématique #{n}" }
  end
end
