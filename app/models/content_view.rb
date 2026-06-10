class ContentView < ApplicationRecord
  belongs_to :content, counter_cache: :views_count
  belongs_to :user, optional: true
end
