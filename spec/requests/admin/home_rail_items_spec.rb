require 'rails_helper'

RSpec.describe "Admin::HomeRailItems", type: :request do
  def published_content(title: "Vidéo publiée")
    content = create(:content, status: "ready", title: title)
    content.thematiques << create(:thematique)
    content.update!(status: "published")
    content
  end

  describe "POST /admin/home_rails/:home_rail_id/home_rail_items" do
    it "adds a content to the rail and logs the action" do
      admin = create(:user, :admin)
      home_rail = create(:home_rail)
      content = published_content
      sign_in admin

      post admin_home_rail_home_rail_items_path(home_rail.id), params: { home_rail_item: { item_type: "Content", item_id: content.id } }

      expect(response).to redirect_to(edit_admin_home_rail_path(home_rail.id))
      expect(home_rail.home_rail_items.reload.first.item).to eq(content)

      log = AdminActionLog.last
      expect(log.action).to eq("home_rail_item.created")
    end

    it "adds a public playlist to the rail" do
      admin = create(:user, :admin)
      home_rail = create(:home_rail)
      playlist = create(:playlist, visibility: "public", title: "Ma sélection")
      sign_in admin

      post admin_home_rail_home_rail_items_path(home_rail.id), params: { home_rail_item: { item_type: "Playlist", item_id: playlist.id } }

      expect(response).to redirect_to(edit_admin_home_rail_path(home_rail.id))
      expect(home_rail.home_rail_items.reload.first.item).to eq(playlist)
    end

    it "rejects an invalid item type" do
      admin = create(:user, :admin)
      home_rail = create(:home_rail)
      sign_in admin

      post admin_home_rail_home_rail_items_path(home_rail.id), params: { home_rail_item: { item_type: "User", item_id: admin.id } }

      expect(response).to redirect_to(edit_admin_home_rail_path(home_rail.id))
      expect(home_rail.home_rail_items.reload).to be_empty
    end
  end

  describe "DELETE /admin/home_rails/:home_rail_id/home_rail_items/:id" do
    it "removes the item from the rail and logs the action" do
      admin = create(:user, :admin)
      home_rail = create(:home_rail)
      content = published_content
      home_rail_item = create(:home_rail_item, home_rail: home_rail, item: content)
      sign_in admin

      delete admin_home_rail_home_rail_item_path(home_rail.id, home_rail_item)

      expect(response).to redirect_to(edit_admin_home_rail_path(home_rail.id))
      expect(home_rail.home_rail_items.reload).to be_empty

      log = AdminActionLog.last
      expect(log.action).to eq("home_rail_item.destroyed")
    end
  end

  describe "PATCH /admin/home_rails/:home_rail_id/home_rail_items/:id/move_up and move_down" do
    it "swaps positions with the adjacent item" do
      admin = create(:user, :admin)
      home_rail = create(:home_rail)
      first_item = create(:home_rail_item, home_rail: home_rail, item: published_content(title: "Premier"), position: 0)
      second_item = create(:home_rail_item, home_rail: home_rail, item: published_content(title: "Second"), position: 1)
      sign_in admin

      patch move_down_admin_home_rail_home_rail_item_path(home_rail.id, first_item)

      expect(first_item.reload.position).to eq(1)
      expect(second_item.reload.position).to eq(0)
    end
  end
end
