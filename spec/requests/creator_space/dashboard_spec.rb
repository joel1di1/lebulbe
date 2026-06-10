require 'rails_helper'

RSpec.describe "CreatorSpace::Dashboard", type: :request do
  describe "GET /espace-createur/dashboard" do
    it "requires authentication" do
      get creator_space_dashboard_path

      expect(response).to redirect_to(new_user_session_path)
    end

    it "denies access to non-creator users" do
      user = create(:user)
      sign_in user

      get creator_space_dashboard_path

      expect(response).to redirect_to(root_path)
    end

    it "shows total views, published count and the contents table" do
      creation = create(:creation)
      published = create(:content, creation: creation, status: "ready", views_count: 10, title: "Vidéo publiée")
      published.thematiques << create(:thematique)
      published.update!(status: "published")
      create(:content, creation: creation, status: "uploading", views_count: 0, title: "Brouillon")
      sign_in creation.user

      get creator_space_dashboard_path

      expect(response).to have_http_status(:ok)
      expect(response.body).to include("Vidéo publiée")
      expect(response.body).to include("Brouillon")
      expect(response.body).to include(published.views_count.to_s)
    end
  end
end
