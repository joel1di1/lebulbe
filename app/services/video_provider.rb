# Thin client for the api.video REST API (https://docs.api.video).
#
# api.video does not publish an official Ruby SDK, so we talk to its HTTP API
# directly with Faraday. Authentication uses short-lived bearer tokens
# obtained from an API key (cf. https://docs.api.video/reference/authentication-guide).
class VideoProvider
  class Error < StandardError; end
  class NotFoundError < Error; end

  BASE_URL = "https://ws.api.video"
  ACCESS_TOKEN_CACHE_KEY = "video_provider/access_token"

  def initialize(api_key: Rails.application.credentials.dig(:api_video, :api_key))
    @api_key = api_key
  end

  # Creates a video object on api.video. Returns the api.video video resource
  # (including its `videoId`).
  def create_video(title:, description: nil)
    request(:post, "/videos", body: { title: title, description: description }.compact)
  end

  # Creates a delegated upload token so that the browser can upload directly
  # to api.video without exposing our API key. The token is not tied to a
  # video: the upload itself carries the `videoId` as a multipart field
  # (the production /upload-tokens endpoint rejects any attribute but `ttl`).
  def create_upload_token(ttl: 3600)
    request(:post, "/upload-tokens", body: { ttl: ttl })
  end

  # Returns the api.video video resource (assets, thumbnail…) merged with its
  # encoding status: `"playable"` (boolean) and `"duration"` (seconds), read
  # from the dedicated /status endpoint since /videos/:id does not expose them.
  def retrieve_video(video_id)
    video = request(:get, "/videos/#{video_id}")
    status = request(:get, "/videos/#{video_id}/status")

    video.merge(
      "playable" => status.dig("encoding", "playable"),
      "duration" => status.dig("encoding", "metadata", "duration")
    )
  end

  def delete_video(video_id)
    request(:delete, "/videos/#{video_id}")
    true
  end

  # Lists the webhooks registered on the api.video account.
  def list_webhooks
    request(:get, "/webhooks").fetch("data")
  end

  # Registers a webhook. Returns the webhook resource, including the
  # `signatureSecret` used to verify incoming notifications.
  def create_webhook(url:, events:)
    request(:post, "/webhooks", body: { url: url, events: events })
  end

  # Re-points an existing webhook at a new URL (used to follow the ngrok
  # tunnel of the DEV webhook, whose URL changes on each restart).
  def update_webhook(webhook_id, url:)
    request(:patch, "/webhooks/#{webhook_id}", body: { url: url })
  end

  private

  def request(method, path, body: nil)
    response = connection.public_send(method, path) do |req|
      req.headers["Authorization"] = "Bearer #{access_token}"
      req.body = body if body
    end

    parse(response)
  end

  def access_token
    Rails.cache.fetch(ACCESS_TOKEN_CACHE_KEY, expires_in: 55.minutes) do
      response = connection.post("/auth/api-key") do |req|
        req.body = { apiKey: @api_key }
      end

      raise Error, "api.video authentication failed (#{response.status})" unless response.success?

      response.body.fetch("access_token")
    end
  end

  def connection
    @connection ||= Faraday.new(url: BASE_URL) do |f|
      f.request :json
      f.response :json, content_type: /\bjson$/
      f.adapter Faraday.default_adapter
    end
  end

  def parse(response)
    raise NotFoundError, "api.video resource not found" if response.status == 404
    raise Error, "api.video request failed (#{response.status}): #{response.body}" unless response.success?

    response.body
  end
end
