require 'rails_helper'

RSpec.describe Content, type: :model do
  subject(:content) { build(:content) }

  describe "associations" do
    it "belongs to a creation" do
      reflection = described_class.reflect_on_association(:creation)
      expect(reflection.macro).to eq(:belongs_to)
    end

    it "has many thematiques through content_thematiques" do
      reflection = described_class.reflect_on_association(:thematiques)
      expect(reflection.macro).to eq(:has_many)
      expect(reflection.options[:through]).to eq(:content_thematiques)
    end

    it "has many playlists through playlist_items" do
      reflection = described_class.reflect_on_association(:playlists)
      expect(reflection.macro).to eq(:has_many)
      expect(reflection.options[:through]).to eq(:playlist_items)
    end

    it "has many watch_progresses and content_views, destroyed with the content" do
      expect(described_class.reflect_on_association(:watch_progresses).options[:dependent]).to eq(:destroy)
      expect(described_class.reflect_on_association(:content_views).options[:dependent]).to eq(:destroy)
    end

    it "can attach a thumbnail" do
      expect(content.thumbnail).to respond_to(:attach)
    end
  end

  describe "validations" do
    it "is valid with the default factory" do
      expect(content).to be_valid
    end

    it "requires a title" do
      content.title = nil

      expect(content).not_to be_valid
      expect(content.errors[:title]).to be_present
    end

    it "requires an api_video_id" do
      content.api_video_id = nil

      expect(content).not_to be_valid
      expect(content.errors[:api_video_id]).to be_present
    end

    it "requires a unique api_video_id" do
      create(:content, api_video_id: "vi-duplicate")
      duplicate = build(:content, api_video_id: "vi-duplicate")

      expect(duplicate).not_to be_valid
      expect(duplicate.errors[:api_video_id]).to be_present
    end

    it "requires at least one thematique when published" do
      content.status = "published"
      content.thematiques = []

      expect(content).not_to be_valid
      expect(content.errors[:thematiques]).to be_present
    end

    it "is valid when published with at least one thematique" do
      content.status = "published"
      content.thematiques = [ build(:thematique) ]

      expect(content).to be_valid
    end
  end

  describe "status enum" do
    it "defaults to uploading" do
      expect(content.status).to eq("uploading")
    end

    it "rejects an invalid status" do
      content.status = "archived"

      expect(content).not_to be_valid
      expect(content.errors[:status]).to be_present
    end
  end

  describe "status transitions" do
    it "allows the documented happy path" do
      content.save!

      expect { content.update!(status: "processing") }.not_to raise_error
      expect { content.update!(status: "ready") }.not_to raise_error

      content.thematiques << create(:thematique)
      expect { content.update!(status: "published") }.not_to raise_error

      expect { content.update!(status: "disabled") }.not_to raise_error
      expect { content.update!(status: "published") }.not_to raise_error
    end

    it "rejects skipping a step" do
      content.save!

      content.status = "ready"

      expect(content).not_to be_valid
      expect(content.errors[:status]).to include("ne peut pas passer de « uploading » à « ready »")
    end

    it "rejects going backwards" do
      content.save!
      content.update!(status: "processing")

      content.status = "uploading"

      expect(content).not_to be_valid
    end
  end

  describe "#published_at" do
    it "is set when the content becomes published" do
      content.save!
      content.update!(status: "processing")
      content.update!(status: "ready")
      content.thematiques << create(:thematique)

      expect { content.update!(status: "published") }.to change(content, :published_at).from(nil)
    end
  end

  describe "friendly_id slug" do
    it "generates a slug from the title, scoped to the creation" do
      content.title = "Mon Premier Épisode"
      content.save!

      expect(content.slug).to eq("mon-premier-episode")
    end

    it "allows the same slug for contents belonging to different creations" do
      first = create(:content, title: "Épisode Pilote")
      second = create(:content, title: "Épisode Pilote")

      expect(first.slug).to eq(second.slug)
      expect(first.creation_id).not_to eq(second.creation_id)
    end
  end
end
