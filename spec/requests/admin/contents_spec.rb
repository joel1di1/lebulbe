require 'rails_helper'

RSpec.describe "Admin::Contents", type: :request do
  describe "GET /admin/contents" do
    it "requires admin access" do
      user = create(:user)
      sign_in user

      get admin_contents_path

      expect(response).to redirect_to(root_path)
    end

    it "lists published contents" do
      admin = create(:user, :admin)
      content = published_content
      sign_in admin

      get admin_contents_path

      expect(response).to have_http_status(:ok)
      expect(response.body).to include(content.title)
    end
  end

  describe "PATCH /admin/contents/:id/disable" do
    it "disables the content with a reason and logs the action" do
      admin = create(:user, :admin)
      content = published_content
      sign_in admin

      patch disable_admin_content_path(content.id), params: { reason: "Contenu non conforme" }

      expect(content.reload.status).to eq("disabled")
      expect(content.moderated_at).to be_present
      expect(response).to redirect_to(admin_contents_path)

      log = AdminActionLog.last
      expect(log.action).to eq("content.disabled")
      expect(log.target).to eq(content)
      expect(JSON.parse(log.metadata)["reason"]).to eq("Contenu non conforme")
    end

    it "requires a reason" do
      admin = create(:user, :admin)
      content = published_content
      sign_in admin

      patch disable_admin_content_path(content.id), params: { reason: "" }

      expect(content.reload.status).to eq("published")
      expect(response).to redirect_to(admin_contents_path)
    end
  end

  describe "PATCH /admin/contents/:id/enable" do
    it "reactivates a moderated content and clears the moderation mark" do
      admin = create(:user, :admin)
      content = published_content
      content.update!(status: "disabled", moderated_at: Time.current)
      sign_in admin

      patch enable_admin_content_path(content.id)

      expect(content.reload.status).to eq("published")
      expect(content.moderated_at).to be_nil
      expect(response).to redirect_to(admin_contents_path)
    end
  end
end
