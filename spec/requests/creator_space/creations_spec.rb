require 'rails_helper'

RSpec.describe "CreatorSpace::Creations", type: :request do
  describe "GET /espace-createur/creation/edit" do
    it "renders the univers form" do
      creation = create(:creation)
      sign_in creation.user

      get edit_creator_space_creation_path

      expect(response).to have_http_status(:ok)
      expect(response.body).to include("Mon univers")
    end
  end

  describe "PATCH /espace-createur/creation" do
    it "updates colors and social URLs" do
      creation = create(:creation)
      sign_in creation.user

      patch creator_space_creation_path, params: {
        creation: { primary_color: "#123456", secondary_color: "#abcdef", bluesky_url: "https://bsky.app/profile/test" }
      }

      expect(response).to redirect_to(edit_creator_space_creation_path)
      creation.reload
      expect(creation.primary_color).to eq("#123456")
      expect(creation.secondary_color).to eq("#abcdef")
      expect(creation.bluesky_url).to eq("https://bsky.app/profile/test")
    end
  end
end
