require 'rails_helper'

RSpec.describe PollVideoStatusJob, type: :job do
  describe "#perform" do
    it "marks processing contents as ready once api.video reports them encoded" do
      ready_content = create(:content, api_video_id: "vi-ready", status: "processing")
      pending_content = create(:content, api_video_id: "vi-pending", status: "processing")
      published_content = create(:content, api_video_id: "vi-published", status: "uploading")

      stub_api_video_auth
      stub_request(:get, "https://ws.api.video/videos/vi-ready").to_return(
        status: 200,
        body: {
          videoId: "vi-ready",
          duration: 42,
          assets: { hls: "https://vod.api.video/vi-ready/hls/manifest.m3u8", thumbnail: "https://vod.api.video/vi-ready/thumbnail.jpg" }
        }.to_json,
        headers: { "Content-Type" => "application/json" }
      )
      stub_request(:get, "https://ws.api.video/videos/vi-pending").to_return(
        status: 200,
        body: { videoId: "vi-pending", assets: {} }.to_json,
        headers: { "Content-Type" => "application/json" }
      )

      described_class.new.perform

      expect(ready_content.reload).to be_ready
      expect(ready_content.duration_seconds).to eq(42)
      expect(pending_content.reload).to be_processing
      expect(published_content.reload).to be_uploading
      expect(a_request(:get, "https://ws.api.video/videos/vi-published")).not_to have_been_made
    end

    it "logs and continues when api.video returns an error for one content" do
      failing_content = create(:content, api_video_id: "vi-error", status: "processing")
      ok_content = create(:content, api_video_id: "vi-ok", status: "processing")

      stub_api_video_auth
      stub_request(:get, "https://ws.api.video/videos/vi-error").to_return(status: 500, body: "{}")
      stub_request(:get, "https://ws.api.video/videos/vi-ok").to_return(
        status: 200,
        body: {
          videoId: "vi-ok",
          duration: 10,
          assets: { hls: "https://vod.api.video/vi-ok/hls/manifest.m3u8", thumbnail: "https://vod.api.video/vi-ok/thumbnail.jpg" }
        }.to_json,
        headers: { "Content-Type" => "application/json" }
      )

      described_class.new.perform

      expect(failing_content.reload).to be_processing
      expect(ok_content.reload).to be_ready
    end
  end
end
