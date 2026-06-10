FactoryBot.define do
  factory :admin_action_log do
    association :admin, factory: %i[user admin]
    action { "promote_to_creator" }
    association :target, factory: :user
    metadata { { reason: "test" }.to_json }
  end
end
