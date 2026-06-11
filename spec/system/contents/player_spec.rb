require "rails_helper"

RSpec.describe "Content player", type: :system, js: true do
  it "loads the api.video player when the thumbnail is clicked" do
    content = published_content

    visit content_path(content.creation.slug, content.slug)

    find("[data-action='player#play']").click

    iframe = find("iframe", visible: false)
    expect(iframe[:src]).to include("embed.api.video/vod/#{content.api_video_id}")
    expect(find("[data-player-target='thumbnail']", visible: false)).not_to be_visible
  end
end
