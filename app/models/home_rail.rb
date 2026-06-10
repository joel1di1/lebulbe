class HomeRail < ApplicationRecord
  has_many :home_rail_items, dependent: :destroy

  validates :title, presence: true
end
