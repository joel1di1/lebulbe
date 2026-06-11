require "rails_helper"

RSpec.describe "Sign up", type: :system do
  it "lets a visitor create an account and signs them in" do
    visit new_user_registration_path

    fill_in "Adresse e-mail", with: "visiteuse@example.com"
    fill_in "Identifiant", with: "visiteuse"
    fill_in "Mot de passe", with: "motdepasse123"
    fill_in "Confirmation du mot de passe", with: "motdepasse123"
    click_button "Inscription"

    expect(page).to have_content("Bienvenue ! Vous vous êtes bien enregistré(e).")
    expect(page).to have_content("Mon compte")
  end

  it "shows the error when the username is already taken" do
    create(:user, username: "occupe")

    visit new_user_registration_path

    fill_in "Adresse e-mail", with: "visiteuse@example.com"
    fill_in "Identifiant", with: "occupe"
    fill_in "Mot de passe", with: "motdepasse123"
    fill_in "Confirmation du mot de passe", with: "motdepasse123"
    click_button "Inscription"

    expect(page).to have_content("est déjà utilisé")
    expect(page).not_to have_content("Mon compte")
  end
end
