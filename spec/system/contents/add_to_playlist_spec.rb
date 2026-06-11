require "rails_helper"

RSpec.describe "Add to playlist", type: :system, js: true do
  it "creates a playlist and adds the content without a full page reload" do
    user = create(:user)
    content = published_content
    sign_in user

    visit content_path(content.creation.slug, content.slug)

    find("summary", text: "Ajouter à une playlist").click
    fill_in "Nouvelle playlist", with: "Mes pépites"
    click_on "Créer et ajouter"

    within("turbo-frame#add_to_playlist_#{content.id}") do
      expect(page).to have_css("li", text: "Mes pépites", visible: :all)
      expect(page).to have_button("Retirer", visible: :all)
    end
  end
end
