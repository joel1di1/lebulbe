FactoryBot.define do
  factory :playlist_item do
    playlist
    content
    position { 0 }
  end
end
