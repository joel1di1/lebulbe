require 'rails_helper'

RSpec.describe Creation, type: :model do
  subject(:creation) { build(:creation) }

  describe "associations" do
    it "belongs to a user" do
      reflection = described_class.reflect_on_association(:user)
      expect(reflection.macro).to eq(:belongs_to)
    end

    it "has many contents" do
      reflection = described_class.reflect_on_association(:contents)
      expect(reflection.macro).to eq(:has_many)
      expect(reflection.options[:dependent]).to eq(:destroy)
    end

    it "has many social_links" do
      reflection = described_class.reflect_on_association(:social_links)
      expect(reflection.macro).to eq(:has_many)
      expect(reflection.options[:dependent]).to eq(:destroy)
    end

    it "has many donation_widgets" do
      reflection = described_class.reflect_on_association(:donation_widgets)
      expect(reflection.macro).to eq(:has_many)
      expect(reflection.options[:dependent]).to eq(:destroy)
    end

    it "can attach a banner, a logo and an avatar" do
      expect(creation.banner).to respond_to(:attach)
      expect(creation.logo).to respond_to(:attach)
      expect(creation.avatar).to respond_to(:attach)
    end
  end

  describe "validations" do
    it "is valid with the default factory" do
      expect(creation).to be_valid
    end

    it "requires a title" do
      creation.title = nil

      expect(creation).not_to be_valid
      expect(creation.errors[:title]).to be_present
    end

    it "only allows one creation per user" do
      user = create(:user, :creator)
      create(:creation, user: user)
      duplicate = build(:creation, user: user)

      expect(duplicate).not_to be_valid
    end
  end

  describe "friendly_id slug" do
    it "generates a slug from the title on creation" do
      creation.title = "Les Aventures de Léo"
      creation.save!

      expect(creation.slug).to eq("les-aventures-de-leo")
    end

    it "keeps old slugs in history when the title changes" do
      creation.title = "Ancien Titre"
      creation.save!
      old_slug = creation.slug

      creation.update!(title: "Nouveau Titre")

      expect(Creation.friendly.find(old_slug)).to eq(creation)
      expect(Creation.friendly.find(creation.slug)).to eq(creation)
      expect(creation.slug).not_to eq(old_slug)
    end
  end
end
