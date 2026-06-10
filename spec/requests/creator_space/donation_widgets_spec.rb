require 'rails_helper'

RSpec.describe "CreatorSpace::DonationWidgets", type: :request do
  describe "POST /espace-createur/donation_widgets" do
    it "adds a donation widget to the Création" do
      creation = create(:creation)
      sign_in creation.user

      expect {
        post creator_space_donation_widgets_path, params: { donation_widget: { label: "Soutenir sur Tipeee", url: "https://tipeee.com/test" } }
      }.to change(creation.donation_widgets, :count).by(1)

      expect(response).to redirect_to(edit_creator_space_creation_path)
    end
  end

  describe "PATCH /espace-createur/donation_widgets/:id" do
    it "updates the donation widget" do
      creation = create(:creation)
      donation_widget = create(:donation_widget, creation: creation)
      sign_in creation.user

      patch creator_space_donation_widget_path(donation_widget), params: { donation_widget: { label: "Nouveau libellé" } }

      expect(donation_widget.reload.label).to eq("Nouveau libellé")
    end
  end

  describe "DELETE /espace-createur/donation_widgets/:id" do
    it "removes the donation widget" do
      creation = create(:creation)
      donation_widget = create(:donation_widget, creation: creation)
      sign_in creation.user

      expect {
        delete creator_space_donation_widget_path(donation_widget)
      }.to change(creation.donation_widgets, :count).by(-1)
    end
  end

  describe "PATCH /espace-createur/donation_widgets/:id/move_up and /move_down" do
    it "swaps the position with the next sibling" do
      creation = create(:creation)
      first = create(:donation_widget, creation: creation, position: 0)
      second = create(:donation_widget, creation: creation, position: 1)
      sign_in creation.user

      patch move_down_creator_space_donation_widget_path(first)

      expect(first.reload.position).to eq(1)
      expect(second.reload.position).to eq(0)
    end
  end
end
