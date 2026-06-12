require 'rails_helper'

RSpec.describe "Admin::Dashboard", type: :request do
  describe "GET /admin" do
    it "requires authentication" do
      get admin_root_path

      expect(response).to redirect_to(new_user_session_path)
    end

    it "denies access to non-admin users" do
      user = create(:user)
      sign_in user

      get admin_root_path

      expect(response).to redirect_to(root_path)
    end

    it "shows the dashboard stats to admins" do
      admin = create(:user, :admin)
      creation = create(:creation)
      content = create(:content, creation: creation, status: "ready", views_count: 5, title: "Vidéo publiée")
      content.thematiques << create(:thematique)
      content.update!(status: "published")
      sign_in admin

      get admin_root_path

      expect(response).to have_http_status(:ok)
      expect(response.body).to include("Vidéo publiée")
      expect(response.body).to include("Tableau de bord")
    end
  end

  describe "GET /admin/dashboard" do
    it "shows the dashboard stats to admins" do
      admin = create(:user, :admin)
      sign_in admin

      get admin_dashboard_path

      expect(response).to have_http_status(:ok)
      expect(response.body).to include("Tableau de bord")
    end
  end
end
