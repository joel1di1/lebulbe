require "rails_helper"

RSpec.describe "Admin impersonation", type: :system do
  it "lets an admin browse as a user and come back to their own account" do
    admin = create(:user, :admin)
    create(:user, username: "curieuse")
    sign_in admin

    visit admin_users_path
    click_button "Se connecter en tant que"

    expect(page).to have_content("Vous naviguez en tant que")
    expect(page).to have_content("curieuse")

    click_button "Revenir à mon compte"

    expect(page).to have_content("Utilisateurs")
    expect(page).not_to have_content("Vous naviguez en tant que")
  end
end
