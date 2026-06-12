require 'rails_helper'

RSpec.describe "Admin::HomeRails", type: :request do
  describe "GET /admin/home_rails" do
    it "requires admin access" do
      user = create(:user)
      sign_in user

      get admin_home_rails_path

      expect(response).to redirect_to(root_path)
    end

    it "lists home rails" do
      admin = create(:user, :admin)
      home_rail = create(:home_rail, title: "Nouveautés")
      sign_in admin

      get admin_home_rails_path

      expect(response).to have_http_status(:ok)
      expect(response.body).to include(home_rail.title)
    end
  end

  describe "GET /admin/home_rails/:id/edit" do
    it "ignores home rail items whose target was deleted" do
      admin = create(:user, :admin)
      home_rail = create(:home_rail, title: "Nouveautés")
      content = create(:content)
      create(:home_rail_item, home_rail: home_rail, item: content)
      content.delete # simulate a legacy orphaned item (target deleted without cleanup)
      sign_in admin

      get edit_admin_home_rail_path(home_rail.id)

      expect(response).to have_http_status(:ok)
    end
  end

  describe "POST /admin/home_rails" do
    it "creates a home rail and logs the action" do
      admin = create(:user, :admin)
      sign_in admin

      post admin_home_rails_path, params: { home_rail: { title: "Coups de cœur" } }

      expect(response).to redirect_to(admin_home_rails_path)
      home_rail = HomeRail.find_by(title: "Coups de cœur")
      expect(home_rail).to be_present

      log = AdminActionLog.last
      expect(log.action).to eq("home_rail.created")
      expect(log.target).to eq(home_rail)
    end
  end

  describe "PATCH /admin/home_rails/:id" do
    it "updates the home rail and logs the action" do
      admin = create(:user, :admin)
      home_rail = create(:home_rail, title: "Nouveautés")
      sign_in admin

      patch admin_home_rail_path(home_rail.id), params: { home_rail: { title: "À la une" } }

      expect(response).to redirect_to(admin_home_rails_path)
      expect(home_rail.reload.title).to eq("À la une")

      log = AdminActionLog.last
      expect(log.action).to eq("home_rail.updated")
    end
  end

  describe "PATCH /admin/home_rails/:id/move_up and move_down" do
    it "swaps positions with the adjacent rail" do
      admin = create(:user, :admin)
      first_rail = create(:home_rail, title: "Premier", position: 0)
      second_rail = create(:home_rail, title: "Second", position: 1)
      sign_in admin

      patch move_down_admin_home_rail_path(first_rail.id)

      expect(first_rail.reload.position).to eq(1)
      expect(second_rail.reload.position).to eq(0)
    end
  end

  describe "PATCH /admin/home_rails/:id/toggle_published" do
    it "toggles the published flag and logs the action" do
      admin = create(:user, :admin)
      home_rail = create(:home_rail, published: true)
      sign_in admin

      patch toggle_published_admin_home_rail_path(home_rail.id)

      expect(home_rail.reload.published).to be(false)

      log = AdminActionLog.last
      expect(log.action).to eq("home_rail.published_toggled")
    end
  end

  describe "DELETE /admin/home_rails/:id" do
    it "destroys the home rail and logs the action" do
      admin = create(:user, :admin)
      home_rail = create(:home_rail)
      sign_in admin

      delete admin_home_rail_path(home_rail.id)

      expect(response).to redirect_to(admin_home_rails_path)
      expect(HomeRail.find_by(id: home_rail.id)).to be_nil

      log = AdminActionLog.last
      expect(log.action).to eq("home_rail.destroyed")
    end
  end
end
