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
  end
end
