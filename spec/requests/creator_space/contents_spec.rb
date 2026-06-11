require 'rails_helper'

RSpec.describe "CreatorSpace::Contents", type: :request do
  describe "access control" do
    it "redirects signed-out visitors to sign in" do
      get "/espace-createur/contenus"

      expect(response).to redirect_to(new_user_session_path)
    end

    it "redirects users without a Création" do
      sign_in create(:user, :creator)

      get "/espace-createur/contenus"

      expect(response).to redirect_to(root_path)
    end

    it "redirects non-creator users" do
      sign_in create(:user)

      get "/espace-createur/contenus"

      expect(response).to redirect_to(root_path)
    end
  end

  describe "GET /espace-createur/contenus" do
    it "lists the creator's contents" do
      creation = create(:creation)
      content = create(:content, creation: creation, title: "Mon premier épisode")

      sign_in creation.user

      get "/espace-createur/contenus"

      expect(response).to have_http_status(:ok)
      expect(response.body).to include("Mon premier épisode")
    end

    it "offers the public link and its copy button for published contents only" do
      creation = create(:creation)
      published = published_content(creation: creation)
      create(:content, creation: creation, status: "ready")

      sign_in creation.user

      get "/espace-createur/contenus"

      expect(response.body).to include(content_url(creation.slug, published.slug))
      expect(response.body.scan("Copier le lien public").size).to eq(1)
      expect(response.body.scan(">Voir<").size).to eq(1)
    end
  end

  describe "POST /espace-createur/contenus" do
    it "creates a video on api.video and a processing-pending content" do
      creation = create(:creation)
      sign_in creation.user

      stub_api_video_auth
      stub_request(:post, "https://ws.api.video/videos")
        .to_return(status: 201, body: { videoId: "vi-new" }.to_json, headers: { "Content-Type" => "application/json" })

      expect {
        post "/espace-createur/contenus", params: { content: { title: "Nouvel épisode", description: "Une description" } }
      }.to change(Content, :count).by(1)

      content = creation.contents.last
      expect(content.title).to eq("Nouvel épisode")
      expect(content.api_video_id).to eq("vi-new")
      expect(content).to be_uploading
      expect(response).to redirect_to(edit_creator_space_content_path(content))
    end

    it "does not call api.video when the form is invalid" do
      creation = create(:creation)
      sign_in creation.user

      expect {
        post "/espace-createur/contenus", params: { content: { title: "" } }
      }.not_to change(Content, :count)

      expect(response).to have_http_status(:unprocessable_content)
    end

    it "deletes the remote video when the content cannot be saved after its creation on api.video" do
      creation = create(:creation)
      create(:content, api_video_id: "vi-new")
      sign_in creation.user

      stub_api_video_auth
      stub_request(:post, "https://ws.api.video/videos")
        .to_return(status: 201, body: { videoId: "vi-new" }.to_json, headers: { "Content-Type" => "application/json" })
      delete_stub = stub_request(:delete, "https://ws.api.video/videos/vi-new").to_return(status: 204)

      expect {
        post "/espace-createur/contenus", params: { content: { title: "Doublon api.video" } }
      }.not_to change(Content, :count)

      expect(response).to have_http_status(:unprocessable_content)
      expect(delete_stub).to have_been_requested
    end
  end

  describe "GET /espace-createur/contenus/:id/edit" do
    it "renders the upload form with a delegated upload token for an uploading content" do
      creation = create(:creation)
      content = create(:content, creation: creation, status: "uploading")
      sign_in creation.user

      stub_api_video_auth
      stub_request(:post, "https://ws.api.video/upload-tokens")
        .to_return(status: 201, body: { token: "to-456" }.to_json, headers: { "Content-Type" => "application/json" })

      get edit_creator_space_content_path(content)

      expect(response).to have_http_status(:ok)
      expect(response.body).to include("to-456")
    end
  end

  describe "PATCH /espace-createur/contenus/:id" do
    it "updates the content's metadata" do
      creation = create(:creation)
      content = create(:content, creation: creation)
      thematique = create(:thematique)
      sign_in creation.user

      patch creator_space_content_path(content), params: {
        content: { title: "Titre modifié", description: "Nouvelle description", thematique_ids: [ thematique.id ] }
      }

      expect(response).to redirect_to(edit_creator_space_content_path(content.reload))
      expect(content.title).to eq("Titre modifié")
      expect(content.thematiques).to eq([ thematique ])
    end
  end

  describe "PATCH /espace-createur/contenus/:id/uploaded" do
    it "transitions the content from uploading to processing" do
      creation = create(:creation)
      content = create(:content, creation: creation, status: "uploading")
      sign_in creation.user

      patch uploaded_creator_space_content_path(content)

      expect(response).to have_http_status(:ok)
      expect(content.reload).to be_processing
    end

    it "is idempotent when the browser notifies twice" do
      creation = create(:creation)
      content = create(:content, creation: creation, status: "processing")
      sign_in creation.user

      patch uploaded_creator_space_content_path(content)

      expect(response).to have_http_status(:ok)
      expect(content.reload).to be_processing
    end
  end

  describe "PATCH /espace-createur/contenus/:id/publish and /unpublish" do
    it "publishes a ready content with at least one thematique" do
      creation = create(:creation)
      content = create(:content, creation: creation, status: "ready")
      content.thematiques << create(:thematique)
      sign_in creation.user

      patch publish_creator_space_content_path(content)

      expect(response).to redirect_to(creator_space_contents_path)
      expect(content.reload).to be_published
    end

    it "refuses to republish a content disabled by moderation" do
      creation = create(:creation)
      content = create(:content, creation: creation, status: "ready")
      content.thematiques << create(:thematique)
      content.update!(status: "published")
      content.update!(status: "disabled", moderated_at: Time.current)
      sign_in creation.user

      patch publish_creator_space_content_path(content)

      expect(response).to redirect_to(creator_space_contents_path)
      expect(content.reload).to be_disabled
    end

    it "refuses to publish a content without thematiques" do
      creation = create(:creation)
      content = create(:content, creation: creation, status: "ready")
      sign_in creation.user

      patch publish_creator_space_content_path(content)

      expect(response).to redirect_to(creator_space_contents_path)
      expect(content.reload).to be_ready
    end

    it "unpublishes a published content" do
      creation = create(:creation)
      content = create(:content, creation: creation, status: "ready")
      content.thematiques << create(:thematique)
      content.update!(status: "published")
      sign_in creation.user

      patch unpublish_creator_space_content_path(content)

      expect(response).to redirect_to(creator_space_contents_path)
      expect(content.reload).to be_disabled
    end
  end

  describe "DELETE /espace-createur/contenus/:id" do
    it "deletes the content and the remote video" do
      creation = create(:creation)
      content = create(:content, creation: creation)
      sign_in creation.user

      stub_api_video_auth
      stub_request(:delete, "https://ws.api.video/videos/#{content.api_video_id}").to_return(status: 204)

      expect {
        delete creator_space_content_path(content)
      }.to change(Content, :count).by(-1)

      expect(response).to redirect_to(creator_space_contents_path)
    end
  end
end
