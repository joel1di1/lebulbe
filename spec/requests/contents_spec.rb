require 'rails_helper'

RSpec.describe "Contents", type: :request do
  describe "GET /c/:creation_slug/:content_slug" do
    it "renders the Contenu page for the current slugs" do
      creation = create(:creation, title: "Un Café Décroissant")
      content = published_content(title: "Pourquoi décroître ?", creation: creation)

      get "/c/#{creation.slug}/#{content.slug}"

      expect(response).to have_http_status(:ok)
      expect(response.body).to include("Pourquoi décroître ?")
    end

    it "redirects permanently when the Création slug has changed" do
      creation = create(:creation, title: "Un Café Décroissant")
      content = published_content(title: "Pourquoi décroître ?", creation: creation)
      old_creation_slug = creation.slug
      creation.update!(title: "Le Café Décroissant")

      get "/c/#{old_creation_slug}/#{content.slug}"

      expect(response).to redirect_to("/c/#{creation.slug}/#{content.slug}")
      expect(response).to have_http_status(:moved_permanently)
    end

    it "returns 404 when the content does not belong to the Création" do
      creation = create(:creation)
      other_creation_content = published_content

      get "/c/#{creation.slug}/#{other_creation_content.slug}"

      expect(response).to have_http_status(:not_found)
    end

    it "returns 404 for a non-published content (dépublié ou modéré)" do
      creation = create(:creation)
      content = published_content(creation: creation)
      content.update!(status: "disabled")

      get "/c/#{creation.slug}/#{content.slug}"

      expect(response).to have_http_status(:not_found)
    end

    it "renders sharing options" do
      creation = create(:creation, title: "Un Café Décroissant")
      content = published_content(title: "Pourquoi décroître ?", creation: creation)

      get "/c/#{creation.slug}/#{content.slug}"

      expect(response.body).to include("Partager sur Bluesky")
      expect(response.body).to include("Partager sur Mastodon")
      expect(response.body).to include("Copier le lien")
      expect(response.body).to include("Partager par e-mail")
    end

    it "shows the add-to-playlist popup to signed-in users only" do
      creation = create(:creation, title: "Un Café Décroissant")
      content = published_content(title: "Pourquoi décroître ?", creation: creation)

      get "/c/#{creation.slug}/#{content.slug}"
      expect(response.body).not_to include("Ajouter à une playlist")

      sign_in create(:user)
      get "/c/#{creation.slug}/#{content.slug}"
      expect(response.body).to include("Ajouter à une playlist")
    end
  end
end
