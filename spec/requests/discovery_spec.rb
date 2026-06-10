require 'rails_helper'

RSpec.describe "Discovery", type: :request do
  describe "GET /surprends-moi" do
    it "redirects to a published content" do
      creation = create(:creation, title: "Un Café Décroissant")
      content = create(:content, creation: creation, status: "ready", title: "Pourquoi décroître ?")
      content.thematiques << create(:thematique)
      content.update!(status: "published")

      get surprise_path

      expect(response).to redirect_to(content_path(creation.slug, content.slug))
    end

    it "redirects to the home page when no content is published" do
      get surprise_path

      expect(response).to redirect_to(root_path)
      follow_redirect!
      expect(response.body).to include("Aucun contenu n&#39;est disponible pour le moment.")
    end

    it "excludes contents already watched by the signed-in user" do
      user = create(:user)
      creation = create(:creation, title: "Un Café Décroissant")

      watched = create(:content, creation: creation, status: "ready", title: "Déjà vu")
      watched.thematiques << create(:thematique)
      watched.update!(status: "published")
      create(:watch_progress, user: user, content: watched)

      unwatched = create(:content, creation: creation, status: "ready", title: "Pas encore vu")
      unwatched.thematiques << create(:thematique)
      unwatched.update!(status: "published")

      sign_in user

      get surprise_path

      expect(response).to redirect_to(content_path(creation.slug, unwatched.slug))
    end
  end
end
