require 'rails_helper'

RSpec.describe "Admin::Users", type: :request do
  describe "GET /admin/users" do
    it "requires admin access" do
      user = create(:user)
      sign_in user

      get admin_users_path

      expect(response).to redirect_to(root_path)
    end

    it "lists all users" do
      admin = create(:user, :admin)
      other = create(:user, username: "michel491")
      sign_in admin

      get admin_users_path

      expect(response).to have_http_status(:ok)
      expect(response.body).to include(other.username)
    end
  end

  describe "PATCH /admin/users/:id/update_role" do
    it "promotes a user to creator and creates a published Création" do
      admin = create(:user, :admin)
      user = create(:user, username: "michel491")
      sign_in admin

      patch update_role_admin_user_path(user), params: { role: "creator" }

      expect(response).to redirect_to(admin_users_path)
      user.reload
      expect(user.role).to eq("creator")
      expect(user.creation).to be_present
      expect(user.creation.published_at).to be_present

      log = AdminActionLog.last
      expect(log.action).to eq("user.role_changed")
      expect(log.target).to eq(user)
    end

    it "republishes an existing Création when re-promoting to creator" do
      admin = create(:user, :admin)
      user = create(:user, username: "michel491")
      creation = create(:creation, user: user, published_at: nil)
      sign_in admin

      patch update_role_admin_user_path(user), params: { role: "creator" }

      expect(creation.reload.published_at).to be_present
    end

    it "unpublishes the Création when demoting a creator" do
      admin = create(:user, :admin)
      user = create(:user, :creator, username: "michel491")
      creation = create(:creation, user: user, published_at: Time.current)
      sign_in admin

      patch update_role_admin_user_path(user), params: { role: "user" }

      expect(user.reload.role).to eq("user")
      expect(creation.reload.published_at).to be_nil
    end

    it "prevents an admin from changing their own role" do
      admin = create(:user, :admin)
      sign_in admin

      patch update_role_admin_user_path(admin), params: { role: "user" }

      expect(admin.reload.role).to eq("admin")
      expect(response).to redirect_to(admin_users_path)
    end
  end
end
