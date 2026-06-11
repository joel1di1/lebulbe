require 'rails_helper'

RSpec.describe "Playlists", type: :request do
  describe "GET /mes-playlists" do
    it "requires authentication" do
      get playlists_path

      expect(response).to redirect_to(new_user_session_path)
    end

    it "lists the user's playlists" do
      user = create(:user)
      playlist = create(:playlist, user: user)
      sign_in user

      get playlists_path

      expect(response).to have_http_status(:ok)
      expect(response.body).to include(playlist.title)
    end

    it "offers the public page link and its copy button for public playlists only" do
      user = create(:user)
      create(:playlist, user: user, title: "Publique", visibility: "public")
      create(:playlist, user: user, title: "Privée", visibility: "private")
      sign_in user

      get playlists_path

      expect(response.body).to include(profile_url(user.username))
      expect(response.body.scan("Copier le lien public").size).to eq(1)
    end

    it "points the public page link to the Création page for creators" do
      creation = create(:creation)
      create(:playlist, user: creation.user, visibility: "public")
      sign_in creation.user

      get playlists_path

      expect(response.body).to include(creation_url(creation.slug))
    end
  end

  describe "POST /mes-playlists" do
    it "creates a playlist for the current user" do
      user = create(:user)
      sign_in user

      expect {
        post playlists_path, params: { playlist: { title: "Mes favoris", visibility: "public" } }
      }.to change(user.playlists, :count).by(1)

      expect(response).to redirect_to(playlists_path)
    end

    it "rejects a playlist without a title" do
      user = create(:user)
      sign_in user

      expect {
        post playlists_path, params: { playlist: { title: "" } }
      }.not_to change(user.playlists, :count)

      expect(response).to have_http_status(:unprocessable_content)
    end

    it "adds the given content to the newly created playlist and redirects back" do
      user = create(:user)
      content = published_content
      sign_in user

      post playlists_path,
        params: { playlist: { title: "Mes favoris" }, content_id: content.id },
        headers: { "HTTP_REFERER" => content_path(content.creation.slug, content.slug) }

      playlist = user.playlists.find_by(title: "Mes favoris")
      expect(playlist.contents).to contain_exactly(content)
      expect(response).to redirect_to(content_path(content.creation.slug, content.slug))
    end

    it "ignores a content the user cannot add (someone else's unpublished content)" do
      user = create(:user)
      content = create(:content, status: "ready")
      sign_in user

      post playlists_path, params: { playlist: { title: "Mes favoris" }, content_id: content.id }

      playlist = user.playlists.find_by(title: "Mes favoris")
      expect(playlist.contents).to be_empty
    end
  end

  describe "GET /mes-playlists/:id/edit" do
    it "shows the playlist's contents and available contents to add" do
      user = create(:user, :creator)
      creation = create(:creation, user: user)
      content = create(:content, creation: creation, status: "ready")
      playlist = create(:playlist, user: user)
      sign_in user

      get edit_playlist_path(playlist)

      expect(response).to have_http_status(:ok)
      expect(response.body).to include(content.title)
    end
  end

  describe "PATCH /mes-playlists/:id" do
    it "updates the playlist" do
      user = create(:user)
      playlist = create(:playlist, user: user, title: "Ancien titre")
      sign_in user

      patch playlist_path(playlist), params: { playlist: { title: "Nouveau titre" } }

      expect(playlist.reload.title).to eq("Nouveau titre")
      expect(response).to redirect_to(playlists_path)
    end

    it "does not allow updating another user's playlist" do
      owner = create(:user)
      playlist = create(:playlist, user: owner)
      other_user = create(:user)
      sign_in other_user

      patch playlist_path(playlist), params: { playlist: { title: "Hack" } }

      expect(response).to have_http_status(:not_found)
      expect(playlist.reload.title).not_to eq("Hack")
    end
  end

  describe "DELETE /mes-playlists/:id" do
    it "removes the playlist" do
      user = create(:user)
      playlist = create(:playlist, user: user)
      sign_in user

      expect {
        delete playlist_path(playlist)
      }.to change(user.playlists, :count).by(-1)

      expect(response).to redirect_to(playlists_path)
    end
  end
end
