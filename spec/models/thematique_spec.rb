require 'rails_helper'

RSpec.describe Thematique, type: :model do
  subject(:thematique) { build(:thematique) }

  describe "associations" do
    it "has many contents through content_thematiques" do
      reflection = described_class.reflect_on_association(:contents)
      expect(reflection.macro).to eq(:has_many)
      expect(reflection.options[:through]).to eq(:content_thematiques)
    end
  end

  describe "validations" do
    it "is valid with the default factory" do
      expect(thematique).to be_valid
    end

    it "requires a name" do
      thematique.name = nil

      expect(thematique).not_to be_valid
      expect(thematique.errors[:name]).to be_present
    end

    it "requires a unique name" do
      create(:thematique, name: "Cuisine")
      duplicate = build(:thematique, name: "Cuisine")

      expect(duplicate).not_to be_valid
      expect(duplicate.errors[:name]).to be_present
    end
  end

  describe "friendly_id slug" do
    it "generates a slug from the name" do
      thematique.name = "Cinéma & Séries"
      thematique.save!

      expect(thematique.slug).to eq("cinema-series")
    end

    it "regenerates the slug when the name changes" do
      thematique.name = "Ancien Nom"
      thematique.save!

      thematique.update!(name: "Nouveau Nom")

      expect(thematique.slug).to eq("nouveau-nom")
    end
  end
end
