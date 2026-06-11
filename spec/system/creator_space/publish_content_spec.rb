require "rails_helper"

RSpec.describe "Publishing a content", type: :system do
  it "publishes a ready content from « mes contenus »" do
    creation = create(:creation)
    content = create(:content, creation: creation, status: "ready", title: "Épisode prêt")
    content.thematiques << create(:thematique)
    sign_in creation.user

    visit creator_space_contents_path
    expect(page).to have_content("Prêt à publier")

    click_button "Publier"

    expect(page).to have_content("Le contenu a été publié.")
    expect(page).to have_content("Publié")
    expect(content.reload).to be_published
  end

  it "shows the error when publishing a content without thématique" do
    creation = create(:creation)
    content = create(:content, creation: creation, status: "ready", title: "Épisode sans thématique")
    sign_in creation.user

    visit creator_space_contents_path
    click_button "Publier"

    expect(page).to have_content("Thématiques doit être rempli(e)")
    expect(page).to have_content("Prêt à publier")
    expect(content.reload).to be_ready
  end
end
