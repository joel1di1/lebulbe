require "rails_helper"

RSpec.describe "Search", type: :system, js: true do
  it "finds a published content from the header search field" do
    published_content(title: "Permaculture au balcon")

    visit root_path
    find_field("q").send_keys("permaculture", :enter)

    expect(page).to have_current_path(/recherche/)
    expect(page).to have_content("Permaculture au balcon")
  end
end
