require 'rails_helper'

RSpec.describe AdminActionLog, type: :model do
  subject(:admin_action_log) { build(:admin_action_log) }

  describe "associations" do
    it "belongs to an admin user" do
      reflection = described_class.reflect_on_association(:admin)
      expect(reflection.macro).to eq(:belongs_to)
      expect(reflection.options[:class_name]).to eq("User")
    end

    it "belongs to a polymorphic target" do
      reflection = described_class.reflect_on_association(:target)
      expect(reflection.macro).to eq(:belongs_to)
      expect(reflection.options[:polymorphic]).to be(true)
    end
  end

  describe "validations" do
    it "is valid with the default factory" do
      expect(admin_action_log).to be_valid
    end

    it "requires an action" do
      admin_action_log.action = nil

      expect(admin_action_log).not_to be_valid
      expect(admin_action_log.errors[:action]).to be_present
    end
  end
end
