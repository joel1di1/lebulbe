require 'rails_helper'

RSpec.describe "Admin::Impersonations", type: :request do
  describe "POST /admin/users/:id/impersonate" do
    it "signs the admin in as the user and logs the action" do
      admin = create(:user, :admin)
      user = create(:user, username: "simple-utilisatrice")
      sign_in admin

      post impersonate_admin_user_path(user)

      expect(response).to redirect_to(root_path)

      get root_path
      expect(response.body).to include("Vous naviguez en tant que")
      expect(response.body).to include("simple-utilisatrice")

      log = AdminActionLog.last
      expect(log.admin).to eq(admin)
      expect(log.action).to eq("user.impersonation_started")
      expect(log.target).to eq(user)
    end

    it "refuses to impersonate another admin" do
      admin = create(:user, :admin)
      other_admin = create(:user, :admin)
      sign_in admin

      post impersonate_admin_user_path(other_admin)

      expect(response).to redirect_to(admin_users_path)

      get root_path
      expect(response.body).not_to include("Vous naviguez en tant que")
    end

    it "is reserved to admins" do
      user = create(:user)
      target = create(:user)
      sign_in user

      post impersonate_admin_user_path(target)

      expect(response).to redirect_to(root_path)

      get root_path
      expect(response.body).not_to include("Vous naviguez en tant que")
    end
  end

  describe "DELETE /impersonation" do
    it "signs the admin back into their own account and logs the action" do
      admin = create(:user, :admin)
      user = create(:user)
      sign_in admin
      post impersonate_admin_user_path(user)

      delete impersonation_path

      expect(response).to redirect_to(admin_users_path)

      get root_path
      expect(response.body).not_to include("Vous naviguez en tant que")

      get admin_users_path
      expect(response).to have_http_status(:ok)

      log = AdminActionLog.last
      expect(log.admin).to eq(admin)
      expect(log.action).to eq("user.impersonation_ended")
      expect(log.target).to eq(user)
    end

    it "redirects to the home page when not impersonating" do
      user = create(:user)
      sign_in user

      delete impersonation_path

      expect(response).to redirect_to(root_path)
    end
  end
end
