require 'rails_helper'

RSpec.describe "Pages", type: :request do
  describe "GET /" do
    it "renders published home rails and creators" do
      creation = create(:creation, title: "Un Café Décroissant")
      content = create(:content, creation: creation, status: "ready", title: "Pourquoi décroître ?")
      content.thematiques << create(:thematique)
      content.update!(status: "published")

      home_rail = create(:home_rail, title: "Derniers contenus")
      create(:home_rail_item, home_rail: home_rail, item: content)

      get root_path

      expect(response).to have_http_status(:ok)
      expect(response.body).to include("Derniers contenus")
      expect(response.body).to include("Pourquoi décroître ?")
      expect(response.body).to include("Un Café Décroissant")
    end

    it "does not show unpublished home rails" do
      home_rail = create(:home_rail, title: "Rail caché", published: false)
      content = create(:content, status: "ready")
      content.thematiques << create(:thematique)
      content.update!(status: "published")
      create(:home_rail_item, home_rail: home_rail, item: content)

      get root_path

      expect(response.body).not_to include("Rail caché")
    end

    it "does not show non-published contents within a rail" do
      home_rail = create(:home_rail, title: "Derniers contenus")
      content = create(:content, title: "Brouillon non publié", status: "uploading")
      create(:home_rail_item, home_rail: home_rail, item: content)

      get root_path

      expect(response.body).not_to include("Brouillon non publié")
    end
  end
end
