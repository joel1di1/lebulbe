require 'rails_helper'

RSpec.describe "PlaylistItems", type: :request do
  describe "POST /mes-playlists/:playlist_id/contenus" do
    it "adds a content to the playlist" do
      user = create(:user, :creator)
      creation = create(:creation, user: user)
      content = create(:content, creation: creation, status: "ready")
      playlist = create(:playlist, user: user)
      sign_in user

      expect {
        post playlist_playlist_items_path(playlist), params: { playlist_item: { content_id: content.id } }
      }.to change(playlist.playlist_items, :count).by(1)

      expect(response).to redirect_to(edit_playlist_path(playlist))
    end
  end

  describe "DELETE /mes-playlists/:playlist_id/contenus/:id" do
    it "removes the content from the playlist" do
      user = create(:user)
      playlist = create(:playlist, user: user)
      playlist_item = create(:playlist_item, playlist: playlist)
      sign_in user

      expect {
        delete playlist_playlist_item_path(playlist, playlist_item)
      }.to change(playlist.playlist_items, :count).by(-1)

      expect(response).to redirect_to(edit_playlist_path(playlist))
    end
  end

  describe "PATCH /mes-playlists/:playlist_id/contenus/:id/move_up and /move_down" do
    it "swaps the position with the next sibling" do
      user = create(:user)
      playlist = create(:playlist, user: user)
      first = create(:playlist_item, playlist: playlist, position: 0)
      second = create(:playlist_item, playlist: playlist, position: 1)
      sign_in user

      patch move_down_playlist_playlist_item_path(playlist, first)

      expect(first.reload.position).to eq(1)
      expect(second.reload.position).to eq(0)
    end
  end
end
