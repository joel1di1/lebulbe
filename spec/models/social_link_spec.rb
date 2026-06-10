require 'rails_helper'

RSpec.describe SocialLink, type: :model do
  subject(:social_link) { build(:social_link) }

  describe "associations" do
    it "belongs to a creation" do
      reflection = described_class.reflect_on_association(:creation)
      expect(reflection.macro).to eq(:belongs_to)
    end
  end

  describe "validations" do
    it "is valid with the default factory" do
      expect(social_link).to be_valid
    end

    it "requires a url" do
      social_link.url = nil

      expect(social_link).not_to be_valid
      expect(social_link.errors[:url]).to be_present
    end
  end

  describe "kind enum" do
    it "defaults to website" do
      expect(social_link.kind).to eq("website")
    end

    it "supports the other kind" do
      social_link.kind = "other"

      expect(social_link.kind).to eq("other")
    end

    it "rejects an invalid kind" do
      social_link.kind = "carrier_pigeon"

      expect(social_link).not_to be_valid
      expect(social_link.errors[:kind]).to be_present
    end
  end
end
