require 'rails_helper'

RSpec.describe "Search", type: :request do
  describe "GET /recherche" do
    it "shows a prompt when no query is given" do
      get recherche_path

      expect(response).to have_http_status(:ok)
      expect(response.body).to include("Saisissez un mot-clé")
    end

    it "finds published contents matching the query" do
      creation = create(:creation, title: "Un Café Décroissant")
      content = create(:content, creation: creation, status: "ready", title: "Pourquoi décroître ?")
      content.thematiques << create(:thematique)
      content.update!(status: "published")

      get recherche_path, params: { q: "décroître" }

      expect(response.body).to include("Pourquoi décroître ?")
    end

    it "does not find non-published contents" do
      creation = create(:creation, title: "Un Café Décroissant")
      create(:content, creation: creation, status: "uploading", title: "Brouillon décroissant")

      get recherche_path, params: { q: "décroissant" }

      expect(response.body).not_to include("Brouillon décroissant")
    end

    it "finds published creations matching the query" do
      create(:creation, title: "Un Café Décroissant")

      get recherche_path, params: { q: "Décroissant" }

      expect(response.body).to include("Un Café Décroissant")
    end
  end
end
