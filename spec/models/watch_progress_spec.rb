require 'rails_helper'

RSpec.describe WatchProgress, type: :model do
  subject(:watch_progress) { build(:watch_progress) }

  describe "associations" do
    it "belongs to a user" do
      reflection = described_class.reflect_on_association(:user)
      expect(reflection.macro).to eq(:belongs_to)
    end

    it "belongs to a content" do
      reflection = described_class.reflect_on_association(:content)
      expect(reflection.macro).to eq(:belongs_to)
    end
  end

  describe "validations" do
    it "is valid with the default factory" do
      expect(watch_progress).to be_valid
    end

    it "does not allow more than one progress per user and content" do
      user = create(:user)
      content = create(:content)
      create(:watch_progress, user: user, content: content)

      duplicate = build(:watch_progress, user: user, content: content)

      expect(duplicate).not_to be_valid
      expect(duplicate.errors[:user_id]).to be_present
    end

    it "requires a non-negative position_seconds" do
      watch_progress.position_seconds = -1

      expect(watch_progress).not_to be_valid
      expect(watch_progress.errors[:position_seconds]).to be_present
    end

    it "allows a position_seconds of zero" do
      watch_progress.position_seconds = 0

      expect(watch_progress).to be_valid
    end
  end
end
