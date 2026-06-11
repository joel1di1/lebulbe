require "rails_helper"

RSpec.describe "Copy public link", type: :system, js: true do
  it "copies the public URL of a published content from « mes contenus »" do
    creation = create(:creation)
    published_content(creation: creation)
    sign_in creation.user

    visit creator_space_contents_path

    click_on "Copier le lien public"

    expect(page).to have_button("Copié !")
  end
end
