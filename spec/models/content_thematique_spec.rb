require 'rails_helper'

RSpec.describe ContentThematique, type: :model do
  subject(:content_thematique) { build(:content_thematique) }

  describe "associations" do
    it "belongs to a content" do
      reflection = described_class.reflect_on_association(:content)
      expect(reflection.macro).to eq(:belongs_to)
    end

    it "belongs to a thematique" do
      reflection = described_class.reflect_on_association(:thematique)
      expect(reflection.macro).to eq(:belongs_to)
    end
  end

  describe "validations" do
    it "is valid with the default factory" do
      expect(content_thematique).to be_valid
    end

    it "does not allow the same thematique twice on the same content" do
      content = create(:content)
      thematique = create(:thematique)
      create(:content_thematique, content: content, thematique: thematique)

      duplicate = build(:content_thematique, content: content, thematique: thematique)

      expect(duplicate).not_to be_valid
      expect(duplicate.errors[:thematique_id]).to be_present
    end
  end
end
