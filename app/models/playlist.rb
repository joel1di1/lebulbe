class Playlist < ApplicationRecord
  belongs_to :user
  has_many :playlist_items, dependent: :destroy
  has_many :contents, through: :playlist_items
  has_many :home_rail_items, as: :item, dependent: :destroy

  enum :visibility, { public: "public", private: "private" }, default: "private", validate: true, prefix: true

  validates :title, presence: true
end
