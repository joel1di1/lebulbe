require 'rails_helper'

RSpec.describe "Profiles", type: :request do
  describe "GET /:username" do
    it "renders the profile page for a registered user" do
      user = create(:user, username: "michel491")

      get "/michel491"

      expect(response).to have_http_status(:ok)
      expect(response.body).to include("michel491")
      expect(user.creation).to be_nil
    end

    it "redirects to the Création page for a creator" do
      creator = create(:user, :creator, username: "mathieu")
      creation = create(:creation, user: creator, title: "Un Café Décroissant")

      get "/mathieu"

      expect(response).to redirect_to("/c/#{creation.slug}")
    end

    it "returns 404 for an unknown username" do
      get "/inconnu"

      expect(response).to have_http_status(:not_found)
    end

    it "shows public playlists to anyone" do
      user = create(:user, username: "michel491")
      playlist = create(:playlist, user: user, title: "Mes favoris", visibility: "public")
      content = create(:content, status: "ready")
      create(:playlist_item, playlist: playlist, content: content)

      get "/michel491"

      expect(response.body).to include("Mes favoris")
      expect(response.body).to include(content.title)
    end

    it "does not show private playlists to other visitors" do
      user = create(:user, username: "michel491")
      create(:playlist, user: user, title: "Privée", visibility: "private")

      get "/michel491"

      expect(response.body).not_to include("Privée")
    end

    it "shows watch history and in-progress contents to the owner only" do
      user = create(:user, username: "michel491")
      content = create(:content, status: "ready", duration_seconds: 100)
      create(:watch_progress, user: user, content: content, position_seconds: 30)
      sign_in user

      get "/michel491"

      expect(response.body).to include("En cours de lecture")
      expect(response.body).to include("Historique de visionnage")
      expect(response.body).to include(content.title)
    end

    it "does not show watch history to other visitors" do
      user = create(:user, username: "michel491")
      content = create(:content, status: "ready", duration_seconds: 100)
      create(:watch_progress, user: user, content: content, position_seconds: 30)

      get "/michel491"

      expect(response.body).not_to include("Historique de visionnage")
    end
  end
end
