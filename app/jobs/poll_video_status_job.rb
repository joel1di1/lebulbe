# Fallback for the api.video webhook: periodically checks contents stuck in
# `processing` and marks them `ready` once api.video reports them encoded.
class PollVideoStatusJob < ApplicationJob
  queue_as :default

  def perform
    provider = VideoProvider.new

    Content.processing.find_each do |content|
      video_data = provider.retrieve_video(content.api_video_id)
      content.mark_ready_from_api_video!(video_data)
    rescue VideoProvider::Error => e
      Rails.logger.error("PollVideoStatusJob: api.video error for content #{content.id}: #{e.message}")
    end
  end
end
