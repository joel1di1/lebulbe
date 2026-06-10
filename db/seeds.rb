# This file should ensure the existence of records required to run the application in every environment (production,
# development, test). The code here should be idempotent so that it can be executed at any point in every environment.
# The data can then be loaded with the bin/rails db:seed command (or created alongside the database with db:setup).

THEMATIQUES = [
  "Alimentation",
  "Énergie",
  "Habitat",
  "Mobilité",
  "Nature & biodiversité",
  "Économie & travail",
  "Société",
  "Cuisine",
  "Voyages"
].freeze

thematiques_by_name = THEMATIQUES.index_with { |name| Thematique.find_or_create_by!(name: name) }

# Walks a freshly created Content through its publication workflow
# (cf. DATA_MODEL.md §6 — uploading → processing → ready → published).
def publish_content!(content, thematiques:, published_at:)
  return unless content.uploading?

  content.update!(status: "processing")
  content.update!(status: "ready")
  content.thematiques = thematiques
  content.update!(status: "published", published_at: published_at)
end

# --- Administration ---------------------------------------------------

User.find_or_create_by!(email: "admin@lebulbe.media") do |user|
  user.username = "equipe-lebulbe"
  user.role = "admin"
  user.password = "password123"
  user.password_confirmation = "password123"
end

# --- Créateurs et leurs Créations --------------------------------------

mathieu = User.find_or_create_by!(email: "mathieu@lebulbe.media") do |user|
  user.username = "mathieu"
  user.role = "creator"
  user.password = "password123"
  user.password_confirmation = "password123"
end

cafe_decroissant = Creation.find_or_create_by!(user: mathieu) do |creation|
  creation.title = "Un Café Décroissant"
  creation.description = "Discussions décontractées sur la décroissance, l'écologie et le monde d'après."
  creation.published_at = 6.months.ago
  creation.primary_color = "#2f6f4f"
  creation.secondary_color = "#f5f5f0"
  creation.bluesky_url = "https://bsky.app/profile/uncafedecroissant.bsky.social"
  creation.mastodon_url = "https://mastodon.social/@uncafedecroissant"
end

camille = User.find_or_create_by!(email: "camille@lebulbe.media") do |user|
  user.username = "camille"
  user.role = "creator"
  user.password = "password123"
  user.password_confirmation = "password123"
end

green_note = Creation.find_or_create_by!(user: camille) do |creation|
  creation.title = "The Green Note"
  creation.description = "Reportages et portraits autour de l'agriculture régénérative et de la biodiversité."
  creation.published_at = 3.months.ago
  creation.primary_color = "#3a5a40"
  creation.secondary_color = "#f0ead6"
  creation.instagram_url = "https://instagram.com/thegreennote"
end

# --- Contenus ------------------------------------------------------------

cafe_contents = [
  {
    api_video_id: "vi-demo-cafe-1",
    title: "Pourquoi décroître ?",
    description: "Premier épisode : on pose les bases de la décroissance, sans tabous.",
    duration_seconds: 1_320,
    thematiques: [ thematiques_by_name["Société"], thematiques_by_name["Économie & travail"] ],
    published_at: 6.months.ago
  },
  {
    api_video_id: "vi-demo-cafe-2",
    title: "Manger local, vraiment ?",
    description: "On démêle le vrai du faux sur l'alimentation locale et de saison.",
    duration_seconds: 980,
    thematiques: [ thematiques_by_name["Alimentation"], thematiques_by_name["Cuisine"] ],
    published_at: 5.months.ago
  },
  {
    api_video_id: "vi-demo-cafe-3",
    title: "Rénover sans se ruiner",
    description: "Petits gestes et gros travaux pour un habitat plus sobre.",
    duration_seconds: 1_540,
    thematiques: [ thematiques_by_name["Habitat"], thematiques_by_name["Économie & travail"] ],
    published_at: 4.months.ago
  }
]

green_note_contents = [
  {
    api_video_id: "vi-demo-green-1",
    title: "Une ferme sans labour",
    description: "Portrait d'une exploitation en agriculture de conservation des sols.",
    duration_seconds: 1_140,
    thematiques: [ thematiques_by_name["Nature & biodiversité"], thematiques_by_name["Alimentation"] ],
    published_at: 3.months.ago
  },
  {
    api_video_id: "vi-demo-green-2",
    title: "Mobilité douce en montagne",
    description: "Comment un village alpin a repensé ses déplacements.",
    duration_seconds: 860,
    thematiques: [ thematiques_by_name["Mobilité"], thematiques_by_name["Voyages"] ],
    published_at: 2.months.ago
  }
]

contents_by_api_video_id = {}

[ [ cafe_decroissant, cafe_contents ], [ green_note, green_note_contents ] ].each do |creation, contents|
  contents.each do |attrs|
    content = Content.find_or_create_by!(api_video_id: attrs[:api_video_id]) do |c|
      c.creation = creation
      c.title = attrs[:title]
      c.description = attrs[:description]
      c.duration_seconds = attrs[:duration_seconds]
      c.api_video_thumbnail_url = "https://cdn.api.video/vod/#{attrs[:api_video_id]}/thumbnail.jpg"
    end

    publish_content!(content, thematiques: attrs[:thematiques], published_at: attrs[:published_at])
    contents_by_api_video_id[attrs[:api_video_id]] = content
  end
end

# --- Playlists publiques des créateurs -----------------------------------

cafe_playlist = Playlist.find_or_create_by!(user: mathieu, title: "Saison 1") do |playlist|
  playlist.visibility = "public"
end

[ "vi-demo-cafe-1", "vi-demo-cafe-2", "vi-demo-cafe-3" ].each_with_index do |api_video_id, index|
  PlaylistItem.find_or_create_by!(playlist: cafe_playlist, content: contents_by_api_video_id[api_video_id]) do |item|
    item.position = index
  end
end

green_note_playlist = Playlist.find_or_create_by!(user: camille, title: "Portraits de fermes") do |playlist|
  playlist.visibility = "public"
end

[ "vi-demo-green-1", "vi-demo-green-2" ].each_with_index do |api_video_id, index|
  PlaylistItem.find_or_create_by!(playlist: green_note_playlist, content: contents_by_api_video_id[api_video_id]) do |item|
    item.position = index
  end
end

# --- Utilisateur curateur (page profil avec playlist publique) -----------

julie = User.find_or_create_by!(email: "julie@example.com") do |user|
  user.username = "julie"
  user.role = "user"
  user.password = "password123"
  user.password_confirmation = "password123"
end

coups_de_coeur = Playlist.find_or_create_by!(user: julie, title: "Mes coups de cœur") do |playlist|
  playlist.visibility = "public"
end

[ "vi-demo-cafe-1", "vi-demo-green-1" ].each_with_index do |api_video_id, index|
  PlaylistItem.find_or_create_by!(playlist: coups_de_coeur, content: contents_by_api_video_id[api_video_id]) do |item|
    item.position = index
  end
end

# --- Rails de la page d'accueil -------------------------------------------

derniers_contenus = HomeRail.find_or_create_by!(title: "Derniers contenus ajoutés") do |rail|
  rail.position = 0
  rail.published = true
end

contents_by_api_video_id.values.sort_by(&:published_at).reverse_each.with_index do |content, index|
  HomeRailItem.find_or_create_by!(home_rail: derniers_contenus, item: content) do |item|
    item.position = index
  end
end

selection = HomeRail.find_or_create_by!(title: "Sélection de la rédaction") do |rail|
  rail.position = 1
  rail.published = true
end

[
  contents_by_api_video_id["vi-demo-cafe-1"],
  contents_by_api_video_id["vi-demo-green-1"]
].each_with_index do |content, index|
  HomeRailItem.find_or_create_by!(home_rail: selection, item: content) do |item|
    item.position = index
  end
end
