require 'rails_helper'

RSpec.describe ContentView, type: :model do
  describe "associations" do
    it "belongs to a content with a views_count counter cache" do
      reflection = described_class.reflect_on_association(:content)
      expect(reflection.macro).to eq(:belongs_to)
      expect(reflection.options[:counter_cache]).to eq(active: true, column: "views_count")
    end

    it "belongs to an optional user" do
      reflection = described_class.reflect_on_association(:user)
      expect(reflection.macro).to eq(:belongs_to)
      expect(reflection.options[:optional]).to be(true)
    end
  end

  describe "validations" do
    it "is valid with the default factory" do
      expect(build(:content_view)).to be_valid
    end

    it "is valid without a user (anonymous view)" do
      expect(build(:content_view, :anonymous)).to be_valid
    end
  end

  describe "counter cache" do
    it "increments the content's views_count when created" do
      content = create(:content)

      expect { create(:content_view, content: content) }.to change { content.reload.views_count }.by(1)
    end

    it "decrements the content's views_count when destroyed" do
      content = create(:content)
      content_view = create(:content_view, content: content)

      expect { content_view.destroy }.to change { content.reload.views_count }.by(-1)
    end
  end
end
