class HomeRailItem < ApplicationRecord
  belongs_to :home_rail
  belongs_to :item, polymorphic: true

  validates :item_type, inclusion: { in: %w[Content Playlist] }
end
