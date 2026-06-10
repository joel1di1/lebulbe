require 'rails_helper'

RSpec.describe HomeRail, type: :model do
  subject(:home_rail) { build(:home_rail) }

  describe "associations" do
    it "has many home_rail_items, destroyed with the rail" do
      reflection = described_class.reflect_on_association(:home_rail_items)
      expect(reflection.macro).to eq(:has_many)
      expect(reflection.options[:dependent]).to eq(:destroy)
    end
  end

  describe "validations" do
    it "is valid with the default factory" do
      expect(home_rail).to be_valid
    end

    it "requires a title" do
      home_rail.title = nil

      expect(home_rail).not_to be_valid
      expect(home_rail.errors[:title]).to be_present
    end
  end

  describe "defaults" do
    it "defaults to position 0 and published true" do
      home_rail.save!

      expect(home_rail.position).to eq(0)
      expect(home_rail.published).to be(true)
    end
  end
end
