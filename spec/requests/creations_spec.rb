require 'rails_helper'

RSpec.describe "Creations", type: :request do
  describe "GET /c/:creation_slug" do
    it "renders the Création page for the current slug" do
      creation = create(:creation, title: "Un Café Décroissant")

      get "/c/#{creation.slug}"

      expect(response).to have_http_status(:ok)
      expect(response.body).to include("Un Café Décroissant")
    end

    it "redirects permanently from a historical slug to the current one" do
      creation = create(:creation, title: "Un Café Décroissant")
      old_slug = creation.slug
      creation.update!(title: "Le Café Décroissant")

      get "/c/#{old_slug}"

      expect(response).to redirect_to("/c/#{creation.slug}")
      expect(response).to have_http_status(:moved_permanently)
    end

    it "returns 404 for an unknown slug" do
      get "/c/inconnu"

      expect(response).to have_http_status(:not_found)
    end
  end
end
