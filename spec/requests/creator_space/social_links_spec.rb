require 'rails_helper'

RSpec.describe "CreatorSpace::SocialLinks", type: :request do
  describe "POST /espace-createur/social_links" do
    it "adds a social link to the Création" do
      creation = create(:creation)
      sign_in creation.user

      expect {
        post creator_space_social_links_path, params: { social_link: { kind: "website", label: "Mon site", url: "https://example.com" } }
      }.to change(creation.social_links, :count).by(1)

      expect(response).to redirect_to(edit_creator_space_creation_path)
    end
  end

  describe "DELETE /espace-createur/social_links/:id" do
    it "removes the social link" do
      creation = create(:creation)
      social_link = create(:social_link, creation: creation)
      sign_in creation.user

      expect {
        delete creator_space_social_link_path(social_link)
      }.to change(creation.social_links, :count).by(-1)
    end
  end

  describe "PATCH /espace-createur/social_links/:id/move_up and /move_down" do
    it "swaps the position with the previous sibling" do
      creation = create(:creation)
      first = create(:social_link, creation: creation, position: 0)
      second = create(:social_link, creation: creation, position: 1)
      sign_in creation.user

      patch move_up_creator_space_social_link_path(second)

      expect(first.reload.position).to eq(1)
      expect(second.reload.position).to eq(0)
    end

    it "does nothing when already first" do
      creation = create(:creation)
      first = create(:social_link, creation: creation, position: 0)
      sign_in creation.user

      patch move_up_creator_space_social_link_path(first)

      expect(first.reload.position).to eq(0)
    end
  end
end
