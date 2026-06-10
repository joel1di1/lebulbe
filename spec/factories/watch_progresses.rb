FactoryBot.define do
  factory :watch_progress do
    user
    content
    position_seconds { 42 }
    duration_seconds { 600 }
  end
end
