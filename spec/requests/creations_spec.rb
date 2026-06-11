require 'rails_helper'

RSpec.describe "Creations", type: :request do
  describe "GET /c/:creation_slug" do
    it "renders the Création page for the current slug" do
      creation = create(:creation, title: "Un Café Décroissant")

      get "/c/#{creation.slug}"

      expect(response).to have_http_status(:ok)
      expect(response.body).to include("Un Café Décroissant")
    end

    it "redirects permanently from a historical slug to the current one" do
      creation = create(:creation, title: "Un Café Décroissant")
      old_slug = creation.slug
      creation.update!(title: "Le Café Décroissant")

      get "/c/#{old_slug}"

      expect(response).to redirect_to("/c/#{creation.slug}")
      expect(response).to have_http_status(:moved_permanently)
    end

    it "returns 404 for an unknown slug" do
      get "/c/inconnu"

      expect(response).to have_http_status(:not_found)
    end

    it "renders social links and donation widgets" do
      creation = create(:creation, title: "Un Café Décroissant")
      social_link = create(:social_link, creation: creation, label: "Mon site", url: "https://example.com")
      donation_widget = create(:donation_widget, creation: creation, label: "Soutenir sur Tipeee", url: "https://tipeee.com/test")

      get "/c/#{creation.slug}"

      expect(response.body).to include(social_link.label)
      expect(response.body).to include(donation_widget.label)
    end

    it "renders the contents of the single public playlist directly, without a section title" do
      creation = create(:creation, title: "Un Café Décroissant")
      playlist = create(:playlist, user: creation.user, title: "Ma seule playlist", visibility: "public")
      content = create(:content, creation: creation, status: "ready", title: "Pourquoi décroître ?")
      content.thematiques << create(:thematique)
      content.update!(status: "published")
      create(:playlist_item, playlist: playlist, content: content, position: 0)

      get "/c/#{creation.slug}"

      expect(response.body).to include("Pourquoi décroître ?")
      expect(response.body).not_to include("Ma seule playlist")
    end

    it "renders each public playlist as its own section when there are several" do
      creation = create(:creation, title: "Un Café Décroissant")
      playlist_a = create(:playlist, user: creation.user, title: "Playlist A", visibility: "public")
      playlist_b = create(:playlist, user: creation.user, title: "Playlist B", visibility: "public")
      content_a = create(:content, creation: creation, status: "ready", title: "Contenu A")
      content_a.thematiques << create(:thematique)
      content_a.update!(status: "published")
      content_b = create(:content, creation: creation, status: "ready", title: "Contenu B")
      content_b.thematiques << create(:thematique)
      content_b.update!(status: "published")
      create(:playlist_item, playlist: playlist_a, content: content_a, position: 0)
      create(:playlist_item, playlist: playlist_b, content: content_b, position: 0)

      get "/c/#{creation.slug}"

      expect(response.body).to include("Playlist A")
      expect(response.body).to include("Playlist B")
      expect(response.body).to include("Contenu A")
      expect(response.body).to include("Contenu B")
    end

    it "lists published contents directly when there is no public playlist" do
      creation = create(:creation, title: "Un Café Décroissant")
      content = create(:content, creation: creation, status: "ready", title: "Pourquoi décroître ?")
      content.thematiques << create(:thematique)
      content.update!(status: "published")

      get "/c/#{creation.slug}"

      expect(response.body).to include("Pourquoi décroître ?")
      expect(response.body).not_to include("Derniers contenus")
    end

    it "shows published contents not filed in any playlist under « Derniers contenus »" do
      creation = create(:creation, title: "Un Café Décroissant")
      playlist = create(:playlist, user: creation.user, title: "Ma playlist", visibility: "public")
      filed = published_content(title: "Contenu rangé", creation: creation)
      create(:playlist_item, playlist: playlist, content: filed, position: 0)
      published_content(title: "Contenu hors playlist", creation: creation)

      get "/c/#{creation.slug}"

      expect(response.body).to include("Contenu rangé")
      expect(response.body).to include("Derniers contenus")
      expect(response.body).to include("Contenu hors playlist")
    end

    it "does not repeat playlist contents in « Derniers contenus »" do
      creation = create(:creation, title: "Un Café Décroissant")
      playlist = create(:playlist, user: creation.user, title: "Ma playlist", visibility: "public")
      filed = published_content(title: "Contenu rangé", creation: creation)
      create(:playlist_item, playlist: playlist, content: filed, position: 0)

      get "/c/#{creation.slug}"

      expect(response.body).not_to include("Derniers contenus")
      expect(response.body.scan("Contenu rangé").size).to eq(1)
    end
  end
end
