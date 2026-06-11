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

  it "resumes at the saved position for a signed-in user" do
    user = create(:user)
    content = published_content
    create(:watch_progress, user: user, content: content, position_seconds: 42)
    sign_in user

    visit content_path(content.creation.slug, content.slug)

    find("[data-action='player#play']").click

    iframe = find("iframe", visible: false)
    # Le PlayerSdk (suivi de progression des connectés) réécrit le fragment
    # en "#api;…;t=42" — on vérifie seulement la position de reprise.
    expect(iframe[:src]).to match(/[#;]t=42/)
  end
end
