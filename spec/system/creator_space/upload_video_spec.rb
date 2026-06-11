require "rails_helper"

# Drives the full browser-side upload journey (Stimulus uploader_controller):
# the file is posted to a local stub of the api.video upload endpoint
# (cf. config.x.api_video.upload_url in config/environments/test.rb).
RSpec.describe "Video upload", type: :system, js: true do
  def stub_upload_token(token)
    stub_api_video_auth
    stub_request(:post, "https://ws.api.video/upload-tokens")
      .to_return(status: 201, body: { token: token }.to_json, headers: { "Content-Type" => "application/json" })
  end

  it "uploads the file directly from the browser and transitions to processing" do
    creation = create(:creation)
    content = create(:content, creation: creation, status: "uploading")
    sign_in creation.user
    stub_upload_token("to-123")

    visit edit_creator_space_content_path(content)

    find("input[data-uploader-target='input']").set(file_fixture("sample_video.mp4").to_s)

    expect(page).to have_content("La vidéo est en cours de traitement par api.video.")
    expect(content.reload).to be_processing
  end

  it "shows the error message when the upload fails" do
    creation = create(:creation)
    content = create(:content, creation: creation, status: "uploading")
    sign_in creation.user
    stub_upload_token("to-fail")

    visit edit_creator_space_content_path(content)

    find("input[data-uploader-target='input']").set(file_fixture("sample_video.mp4").to_s)

    expect(page).to have_content("Erreur lors de l'envoi. Merci de réessayer.")
    expect(content.reload).to be_uploading
  end
end
