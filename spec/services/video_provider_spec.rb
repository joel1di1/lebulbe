require 'rails_helper'

RSpec.describe VideoProvider do
  subject(:provider) { described_class.new(api_key: "test-api-key") }

  describe "#create_video" do
    it "creates a video object on api.video" do
      stub_api_video_auth
      stub_request(:post, "https://ws.api.video/videos")
        .with(body: { title: "Mon contenu", description: "Une description" })
        .to_return(
          status: 201,
          body: { videoId: "vi-123", title: "Mon contenu" }.to_json,
          headers: { "Content-Type" => "application/json" }
        )

      result = provider.create_video(title: "Mon contenu", description: "Une description")

      expect(result["videoId"]).to eq("vi-123")
    end
  end

  describe "#create_upload_token" do
    it "creates a delegated upload token with a time-to-live" do
      stub_api_video_auth
      stub_request(:post, "https://ws.api.video/upload-tokens")
        .with(body: { ttl: 3600 })
        .to_return(
          status: 201,
          body: { token: "to-456" }.to_json,
          headers: { "Content-Type" => "application/json" }
        )

      result = provider.create_upload_token

      expect(result["token"]).to eq("to-456")
    end
  end

  describe "#retrieve_video" do
    it "returns the api.video resource merged with its encoding status" do
      stub_api_video_retrieve_video(
        "vi-123",
        body: {
          videoId: "vi-123",
          assets: { thumbnail: "https://cdn.api.video/vod/vi-123/thumbnail.jpg" },
          metadata: []
        },
        status_body: { encoding: { playable: true, metadata: { duration: 123 } } }
      )

      result = provider.retrieve_video("vi-123")

      expect(result["videoId"]).to eq("vi-123")
      expect(result.dig("assets", "thumbnail")).to eq("https://cdn.api.video/vod/vi-123/thumbnail.jpg")
      expect(result["playable"]).to be(true)
      expect(result["duration"]).to eq(123)
    end

    it "raises a NotFoundError for an unknown video" do
      stub_api_video_retrieve_video("vi-missing", body: { title: "Not Found" }, status: 404)

      expect { provider.retrieve_video("vi-missing") }.to raise_error(VideoProvider::NotFoundError)
    end
  end

  describe "#delete_video" do
    it "deletes the video on api.video" do
      stub_api_video_auth
      stub_request(:delete, "https://ws.api.video/videos/vi-123").to_return(status: 204)

      expect(provider.delete_video("vi-123")).to be(true)
    end
  end

  describe "#list_webhooks" do
    it "returns the webhooks registered on the account" do
      stub_api_video_auth
      stub_request(:get, "https://ws.api.video/webhooks")
        .to_return(
          status: 200,
          body: { data: [ { webhookId: "webhook_1", url: "https://example.com/webhooks/api_video" } ] }.to_json,
          headers: { "Content-Type" => "application/json" }
        )

      result = provider.list_webhooks

      expect(result).to contain_exactly(a_hash_including("webhookId" => "webhook_1"))
    end
  end

  describe "#create_webhook" do
    it "registers a webhook and returns its signature secret" do
      stub_api_video_auth
      stub_request(:post, "https://ws.api.video/webhooks")
        .with(body: { url: "https://example.com/webhooks/api_video", events: [ "video.encoding.quality.completed" ] })
        .to_return(
          status: 201,
          body: { webhookId: "webhook_1", signatureSecret: "sig_sec_123" }.to_json,
          headers: { "Content-Type" => "application/json" }
        )

      result = provider.create_webhook(
        url: "https://example.com/webhooks/api_video",
        events: [ "video.encoding.quality.completed" ]
      )

      expect(result["signatureSecret"]).to eq("sig_sec_123")
    end
  end

  describe "#update_webhook" do
    it "re-points the webhook at a new URL" do
      stub_api_video_auth
      stub_request(:patch, "https://ws.api.video/webhooks/webhook_1")
        .with(body: { url: "https://new.example.com/webhooks/api_video" })
        .to_return(
          status: 200,
          body: { webhookId: "webhook_1", url: "https://new.example.com/webhooks/api_video" }.to_json,
          headers: { "Content-Type" => "application/json" }
        )

      result = provider.update_webhook("webhook_1", url: "https://new.example.com/webhooks/api_video")

      expect(result["url"]).to eq("https://new.example.com/webhooks/api_video")
    end
  end

  describe "authentication" do
    it "raises when the API key is rejected" do
      stub_request(:post, "https://ws.api.video/auth/api-key").to_return(status: 401, body: "{}")

      expect { provider.retrieve_video("vi-123") }.to raise_error(VideoProvider::Error, /authentication failed/)
    end
  end
end
