require "rails_helper"

RSpec.describe "Share", type: :system, js: true do
  it "copies the content link to the clipboard" do
    content = published_content

    visit content_path(content.creation.slug, content.slug)

    click_on "Copier le lien"

    expect(page).to have_button("Lien copié !")
  end
end
