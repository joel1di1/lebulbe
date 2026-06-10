require 'rails_helper'

RSpec.describe Playlist, type: :model do
  subject(:playlist) { build(:playlist) }

  describe "associations" do
    it "belongs to a user" do
      reflection = described_class.reflect_on_association(:user)
      expect(reflection.macro).to eq(:belongs_to)
    end

    it "has many contents through playlist_items" do
      reflection = described_class.reflect_on_association(:contents)
      expect(reflection.macro).to eq(:has_many)
      expect(reflection.options[:through]).to eq(:playlist_items)
    end

    it "destroys playlist_items when destroyed" do
      reflection = described_class.reflect_on_association(:playlist_items)
      expect(reflection.options[:dependent]).to eq(:destroy)
    end
  end

  describe "validations" do
    it "is valid with the default factory" do
      expect(playlist).to be_valid
    end

    it "requires a title" do
      playlist.title = nil

      expect(playlist).not_to be_valid
      expect(playlist.errors[:title]).to be_present
    end
  end

  describe "visibility enum" do
    it "defaults to private" do
      expect(playlist.visibility).to eq("private")
    end

    it "supports public visibility" do
      playlist.visibility = "public"

      expect(playlist.visibility).to eq("public")
    end

    it "rejects an invalid visibility" do
      playlist.visibility = "unlisted"

      expect(playlist).not_to be_valid
      expect(playlist.errors[:visibility]).to be_present
    end
  end
end
