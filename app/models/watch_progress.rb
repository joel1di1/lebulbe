class WatchProgress < ApplicationRecord
  belongs_to :user
  belongs_to :content

  validates :user_id, uniqueness: { scope: :content_id }
  validates :position_seconds, numericality: { greater_than_or_equal_to: 0 }
end
