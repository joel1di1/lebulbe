FactoryBot.define do
  factory :content do
    creation
    sequence(:api_video_id) { |n| "vi#{n}" }
    sequence(:title) { |n| "#{Faker::Lorem.sentence(word_count: 3)} #{n}" }
    description { Faker::Lorem.paragraph }
    duration_seconds { 600 }
    status { "uploading" }
    views_count { 0 }
  end
end
