require 'rails_helper'

RSpec.describe DonationWidget, type: :model do
  subject(:donation_widget) { build(:donation_widget) }

  describe "associations" do
    it "belongs to a creation" do
      reflection = described_class.reflect_on_association(:creation)
      expect(reflection.macro).to eq(:belongs_to)
    end
  end

  describe "validations" do
    it "is valid with the default factory" do
      expect(donation_widget).to be_valid
    end

    it "requires a label" do
      donation_widget.label = nil

      expect(donation_widget).not_to be_valid
      expect(donation_widget.errors[:label]).to be_present
    end

    it "requires a url" do
      donation_widget.url = nil

      expect(donation_widget).not_to be_valid
      expect(donation_widget.errors[:url]).to be_present
    end
  end
end
