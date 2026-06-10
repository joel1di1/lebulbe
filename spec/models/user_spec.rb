require 'rails_helper'

RSpec.describe User, type: :model do
  subject(:user) { build(:user) }

  describe "associations" do
    it "has one creation" do
      reflection = described_class.reflect_on_association(:creation)
      expect(reflection.macro).to eq(:has_one)
      expect(reflection.options[:dependent]).to eq(:destroy)
    end

    it "has many playlists" do
      reflection = described_class.reflect_on_association(:playlists)
      expect(reflection.macro).to eq(:has_many)
      expect(reflection.options[:dependent]).to eq(:destroy)
    end

    it "has many watch_progresses" do
      reflection = described_class.reflect_on_association(:watch_progresses)
      expect(reflection.macro).to eq(:has_many)
      expect(reflection.options[:dependent]).to eq(:destroy)
    end

    it "has many content_views" do
      reflection = described_class.reflect_on_association(:content_views)
      expect(reflection.macro).to eq(:has_many)
      expect(reflection.options[:dependent]).to eq(:nullify)
    end

    it "has many admin_action_logs" do
      reflection = described_class.reflect_on_association(:admin_action_logs)
      expect(reflection.macro).to eq(:has_many)
      expect(reflection.options[:dependent]).to eq(:restrict_with_error)
    end

    it "can attach an avatar and a banner" do
      expect(user.avatar).to respond_to(:attach)
      expect(user.banner).to respond_to(:attach)
    end
  end

  describe "validations" do
    it "is valid with the default factory" do
      expect(user).to be_valid
    end

    it "requires a username" do
      user.username = nil

      expect(user).not_to be_valid
      expect(user.errors[:username]).to be_present
    end

    it "is invalid with a duplicate username" do
      create(:user, username: "alice")
      duplicate = build(:user, username: "alice")

      expect(duplicate).not_to be_valid
      expect(duplicate.errors[:username]).to be_present
    end

    it "is invalid with an uppercase username" do
      user.username = "Alice"

      expect(user).not_to be_valid
      expect(user.errors[:username]).to include("ne doit contenir que des lettres minuscules, chiffres, tirets et underscores")
    end

    it "is invalid with a username containing spaces or special characters" do
      user.username = "alice doe!"

      expect(user).not_to be_valid
    end

    it "is valid with a username made of lowercase letters, digits, dashes and underscores" do
      user.username = "alice-doe_42"

      expect(user).to be_valid
    end
  end

  describe "role enum" do
    it "defaults to user" do
      expect(user.role).to eq("user")
    end

    it "supports creator and admin roles" do
      expect(build(:user, :creator).role).to eq("creator")
      expect(build(:user, :admin).role).to eq("admin")
    end

    it "rejects an invalid role" do
      user.role = "superhero"

      expect(user).not_to be_valid
      expect(user.errors[:role]).to be_present
    end
  end
end
