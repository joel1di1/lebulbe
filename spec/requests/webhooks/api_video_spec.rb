require 'rails_helper'

RSpec.describe "Webhooks::ApiVideo", type: :request do
  # Stubbed rather than read from the encrypted credentials: CI does not have
  # the master key, so the real credentials are not available there.
  let(:secret) { "test-webhook-signature-secret" }

  before do
    allow(Rails.application.credentials).to receive(:dig).and_call_original
    allow(Rails.application.credentials)
      .to receive(:dig).with(:api_video, :webhook_signature_secret).and_return(secret)
  end

  def signed_post(body)
    raw_body = body.to_json
    signature = OpenSSL::HMAC.hexdigest("SHA256", secret, raw_body)

    post "/webhooks/api_video",
         params: raw_body,
         headers: { "Content-Type" => "application/json", "X-Api-Video-Signature" => signature }
  end

  describe "POST /webhooks/api_video" do
    it "marks a processing content as ready once api.video reports it encoded" do
      content = create(:content, api_video_id: "vi-123", status: "processing")
      stub_api_video_retrieve_video(
        "vi-123",
        body: {
          videoId: "vi-123",
          assets: {
            hls: "https://vod.api.video/vi-123/hls/manifest.m3u8",
            thumbnail: "https://vod.api.video/vi-123/thumbnail.jpg"
          }
        },
        status_body: { encoding: { playable: true, metadata: { duration: 123 } } }
      )

      signed_post({ type: "video.encoding.quality.completed", videoId: "vi-123" })

      expect(response).to have_http_status(:ok)
      expect(content.reload).to be_ready
      expect(content.duration_seconds).to eq(123)
      expect(content.api_video_thumbnail_url).to eq("https://vod.api.video/vi-123/thumbnail.jpg")
    end

    it "rejects requests with an invalid signature" do
      content = create(:content, api_video_id: "vi-123", status: "processing")

      post "/webhooks/api_video",
           params: { type: "video.encoding.quality.completed", videoId: "vi-123" }.to_json,
           headers: { "Content-Type" => "application/json", "X-Api-Video-Signature" => "invalid" }

      expect(response).to have_http_status(:unauthorized)
      expect(content.reload).to be_processing
    end

    it "ignores webhooks for unknown videos" do
      signed_post({ type: "video.encoding.quality.completed", videoId: "vi-unknown" })

      expect(response).to have_http_status(:ok)
    end
  end
end
