# Manages the contents of a playlist (cf. SPECIFICATIONS.md §9, M3): adding,
# removing and ↑/↓ reordering. Always redirects back to the playlist's edit
# page.
class PlaylistItemsController < ApplicationController
  include Reorderable

  before_action :authenticate_user!
  before_action :set_playlist
  before_action :set_playlist_item, only: %i[destroy move_up move_down]

  def create
    content = Content.addable_to_playlists_by(current_user).find(params.dig(:playlist_item, :content_id))
    playlist_item = @playlist.playlist_items.build(content: content)
    playlist_item.position = (@playlist.playlist_items.maximum(:position) || -1) + 1

    if playlist_item.save
      redirect_back fallback_location: edit_playlist_path(@playlist), notice: t(".success")
    else
      redirect_back fallback_location: edit_playlist_path(@playlist), alert: playlist_item.errors.full_messages.to_sentence
    end
  end

  def destroy
    @playlist_item.destroy
    redirect_back fallback_location: edit_playlist_path(@playlist), notice: t(".success")
  end

  def move_up
    move_position(@playlist_item, -1, scope: @playlist.playlist_items)
    redirect_to edit_playlist_path(@playlist)
  end

  def move_down
    move_position(@playlist_item, 1, scope: @playlist.playlist_items)
    redirect_to edit_playlist_path(@playlist)
  end

  private

  def set_playlist
    @playlist = current_user.playlists.find(params[:playlist_id])
  end

  def set_playlist_item
    @playlist_item = @playlist.playlist_items.find(params[:id])
  end
end
