# Receives api.video webhook notifications (cf. https://docs.api.video/reference/create-and-manage-webhooks).
#
# Does not inherit from ApplicationController: webhook requests are not
# browser requests, so the `allow_browser` check would reject them, and there
# is no CSRF token to verify.
module Webhooks
  class ApiVideoController < ActionController::Base
    skip_before_action :verify_authenticity_token

    def create
      return head :unauthorized unless valid_signature?

      handle_event(payload)

      head :ok
    end

    private

    def valid_signature?
      secret = Rails.application.credentials.dig(:api_video, signature_secret_key)
      signature = request.headers["X-Api-Video-Signature"]
      return false if secret.blank? || signature.blank?

      expected_signature = OpenSSL::HMAC.hexdigest("SHA256", secret, request.raw_post)
      ActiveSupport::SecurityUtils.secure_compare(expected_signature, signature)
    end

    # The DEV webhook (ngrok) and the production webhook are distinct
    # api.video resources, each with its own signature secret.
    def signature_secret_key
      Rails.env.development? ? :dev_webhook_signature_secret : :webhook_signature_secret
    end

    def payload
      JSON.parse(request.raw_post)
    rescue JSON::ParserError
      {}
    end

    def handle_event(payload)
      video_id = payload["videoId"]
      return if video_id.blank?

      content = Content.find_by(api_video_id: video_id)
      return if content.nil?

      video_data = VideoProvider.new.retrieve_video(video_id)
      content.mark_ready_from_api_video!(video_data)
    end
  end
end
