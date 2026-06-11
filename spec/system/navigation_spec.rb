require "rails_helper"

RSpec.describe "Navigation", type: :system do
  it "renders the header on the home page" do
    visit root_path

    expect(page).to have_link("Surprends-moi")
    expect(page).to have_field("q", type: "search")
  end
end
