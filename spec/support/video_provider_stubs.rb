module VideoProviderStubs
  def stub_api_video_auth
    stub_request(:post, "https://ws.api.video/auth/api-key")
      .to_return(
        status: 200,
        body: { access_token: "test-access-token", refresh_token: "test-refresh-token", expires_in: 3600 }.to_json,
        headers: { "Content-Type" => "application/json" }
      )
  end

  def stub_api_video_retrieve_video(video_id, body:, status: 200, status_body: nil)
    stub_api_video_auth

    stub_request(:get, "https://ws.api.video/videos/#{video_id}")
      .to_return(status: status, body: body.to_json, headers: { "Content-Type" => "application/json" })

    return unless status == 200

    stub_request(:get, "https://ws.api.video/videos/#{video_id}/status")
      .to_return(status: 200, body: (status_body || {}).to_json, headers: { "Content-Type" => "application/json" })
  end
end

RSpec.configure do |config|
  config.include VideoProviderStubs
end
