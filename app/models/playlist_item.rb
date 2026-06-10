class PlaylistItem < ApplicationRecord
  belongs_to :playlist
  belongs_to :content

  validates :content_id, uniqueness: { scope: :playlist_id }
end
