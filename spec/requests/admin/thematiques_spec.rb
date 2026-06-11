require 'rails_helper'

RSpec.describe "Admin::Thematiques", type: :request do
  describe "GET /admin/thematiques" do
    it "requires admin access" do
      user = create(:user)
      sign_in user

      get admin_thematiques_path

      expect(response).to redirect_to(root_path)
    end

    it "lists thematiques" do
      admin = create(:user, :admin)
      thematique = create(:thematique, name: "Permaculture")
      sign_in admin

      get admin_thematiques_path

      expect(response).to have_http_status(:ok)
      expect(response.body).to include(thematique.name)
    end
  end

  describe "POST /admin/thematiques" do
    it "creates a thematique and logs the action" do
      admin = create(:user, :admin)
      sign_in admin

      post admin_thematiques_path, params: { thematique: { name: "Zéro déchet" } }

      expect(response).to redirect_to(admin_thematiques_path)
      thematique = Thematique.find_by(name: "Zéro déchet")
      expect(thematique).to be_present

      log = AdminActionLog.last
      expect(log.action).to eq("thematique.created")
      expect(log.target).to eq(thematique)
    end

    it "rejects an invalid name" do
      admin = create(:user, :admin)
      create(:thematique, name: "Zéro déchet")
      sign_in admin

      post admin_thematiques_path, params: { thematique: { name: "Zéro déchet" } }

      expect(response).to have_http_status(:unprocessable_content)
    end
  end

  describe "PATCH /admin/thematiques/:id" do
    it "updates the thematique and logs the action" do
      admin = create(:user, :admin)
      thematique = create(:thematique, name: "Permaculture")
      sign_in admin

      patch admin_thematique_path(thematique.id), params: { thematique: { name: "Agroécologie" } }

      expect(response).to redirect_to(admin_thematiques_path)
      expect(thematique.reload.name).to eq("Agroécologie")

      log = AdminActionLog.last
      expect(log.action).to eq("thematique.updated")
      expect(log.target).to eq(thematique)
    end
  end

  describe "DELETE /admin/thematiques/:id" do
    it "destroys the thematique and logs the action" do
      admin = create(:user, :admin)
      thematique = create(:thematique, name: "Permaculture")
      sign_in admin

      delete admin_thematique_path(thematique.id)

      expect(response).to redirect_to(admin_thematiques_path)
      expect(Thematique.find_by(id: thematique.id)).to be_nil

      log = AdminActionLog.last
      expect(log.action).to eq("thematique.destroyed")
      expect(JSON.parse(log.metadata)["name"]).to eq("Permaculture")
    end
  end
end
