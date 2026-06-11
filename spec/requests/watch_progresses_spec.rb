require 'rails_helper'

RSpec.describe "WatchProgresses", type: :request do
  describe "POST /watch_progress" do
    it "requires authentication" do
      content = create(:content, status: "ready")

      post watch_progress_path, params: { watch_progress: { content_id: content.id, position_seconds: 12 } }

      expect(response).to redirect_to(new_user_session_path)
    end

    it "creates a watch progress for the current user" do
      user = create(:user)
      content = create(:content, status: "ready")
      sign_in user

      expect {
        post watch_progress_path, params: { watch_progress: { content_id: content.id, position_seconds: 42 } }
      }.to change(user.watch_progresses, :count).by(1)

      expect(response).to have_http_status(:ok)
      expect(user.watch_progresses.find_by(content: content).position_seconds).to eq(42)
    end

    it "updates an existing watch progress instead of creating a new one" do
      user = create(:user)
      content = create(:content, status: "ready")
      create(:watch_progress, user: user, content: content, position_seconds: 10)
      sign_in user

      expect {
        post watch_progress_path, params: { watch_progress: { content_id: content.id, position_seconds: 99 } }
      }.not_to change(user.watch_progresses, :count)

      expect(user.watch_progresses.find_by(content: content).position_seconds).to eq(99)
    end
  end
end
