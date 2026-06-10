FactoryBot.define do
  factory :playlist do
    user
    sequence(:title) { |n| "Playlist #{n}" }
    visibility { "private" }
  end
end
