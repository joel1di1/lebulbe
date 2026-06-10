require 'rails_helper'

RSpec.describe HomeRailItem, type: :model do
  subject(:home_rail_item) { build(:home_rail_item) }

  describe "associations" do
    it "belongs to a home_rail" do
      reflection = described_class.reflect_on_association(:home_rail)
      expect(reflection.macro).to eq(:belongs_to)
    end

    it "belongs to a polymorphic item" do
      reflection = described_class.reflect_on_association(:item)
      expect(reflection.macro).to eq(:belongs_to)
      expect(reflection.options[:polymorphic]).to be(true)
    end
  end

  describe "validations" do
    it "is valid with a content item" do
      expect(home_rail_item).to be_valid
    end

    it "is valid with a playlist item" do
      home_rail_item.item = create(:playlist)

      expect(home_rail_item).to be_valid
    end

    it "rejects an item type that is neither Content nor Playlist" do
      home_rail_item.item = create(:thematique)

      expect(home_rail_item).not_to be_valid
      expect(home_rail_item.errors[:item_type]).to be_present
    end
  end
end
