require 'rails_helper'

RSpec.describe PlaylistItem, type: :model do
  subject(:playlist_item) { build(:playlist_item) }

  describe "associations" do
    it "belongs to a playlist" do
      reflection = described_class.reflect_on_association(:playlist)
      expect(reflection.macro).to eq(:belongs_to)
    end

    it "belongs to a content" do
      reflection = described_class.reflect_on_association(:content)
      expect(reflection.macro).to eq(:belongs_to)
    end
  end

  describe "validations" do
    it "is valid with the default factory" do
      expect(playlist_item).to be_valid
    end

    it "does not allow the same content twice in the same playlist" do
      playlist = create(:playlist)
      content = create(:content)
      create(:playlist_item, playlist: playlist, content: content)

      duplicate = build(:playlist_item, playlist: playlist, content: content)

      expect(duplicate).not_to be_valid
      expect(duplicate.errors[:content_id]).to be_present
    end

    it "allows the same content in different playlists" do
      content = create(:content)
      create(:playlist_item, content: content)

      other = build(:playlist_item, content: content)

      expect(other).to be_valid
    end
  end
end
