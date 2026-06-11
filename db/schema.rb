# This file is auto-generated from the current state of the database. Instead
# of editing this file, please use the migrations feature of Active Record to
# incrementally modify your database, and then regenerate this schema definition.
#
# This file is the source Rails uses to define your schema when running `bin/rails
# db:schema:load`. When creating a new database, `bin/rails db:schema:load` tends to
# be faster and is potentially less error prone than running all of your
# migrations from scratch. Old migrations may fail to apply correctly if those
# migrations use external dependencies or application code.
#
# It's strongly recommended that you check this file into your version control system.

ActiveRecord::Schema[8.1].define(version: 2026_06_11_073554) do
  create_table "active_storage_attachments", force: :cascade do |t|
    t.bigint "blob_id", null: false
    t.datetime "created_at", null: false
    t.string "name", null: false
    t.bigint "record_id", null: false
    t.string "record_type", null: false
    t.index ["blob_id"], name: "index_active_storage_attachments_on_blob_id"
    t.index ["record_type", "record_id", "name", "blob_id"], name: "index_active_storage_attachments_uniqueness", unique: true
  end

  create_table "active_storage_blobs", force: :cascade do |t|
    t.bigint "byte_size", null: false
    t.string "checksum"
    t.string "content_type"
    t.datetime "created_at", null: false
    t.string "filename", null: false
    t.string "key", null: false
    t.text "metadata"
    t.string "service_name", null: false
    t.index ["key"], name: "index_active_storage_blobs_on_key", unique: true
  end

  create_table "active_storage_variant_records", force: :cascade do |t|
    t.bigint "blob_id", null: false
    t.string "variation_digest", null: false
    t.index ["blob_id", "variation_digest"], name: "index_active_storage_variant_records_uniqueness", unique: true
  end

  create_table "admin_action_logs", force: :cascade do |t|
    t.string "action", null: false
    t.integer "admin_id", null: false
    t.datetime "created_at", null: false
    t.text "metadata"
    t.integer "target_id", null: false
    t.string "target_type", null: false
    t.datetime "updated_at", null: false
    t.index ["admin_id"], name: "index_admin_action_logs_on_admin_id"
    t.index ["created_at"], name: "index_admin_action_logs_on_created_at"
    t.index ["target_type", "target_id"], name: "index_admin_action_logs_on_target"
  end

  create_table "content_thematiques", force: :cascade do |t|
    t.integer "content_id", null: false
    t.datetime "created_at", null: false
    t.integer "thematique_id", null: false
    t.datetime "updated_at", null: false
    t.index ["content_id", "thematique_id"], name: "index_content_thematiques_on_content_id_and_thematique_id", unique: true
    t.index ["content_id"], name: "index_content_thematiques_on_content_id"
    t.index ["thematique_id"], name: "index_content_thematiques_on_thematique_id"
  end

  create_table "content_views", force: :cascade do |t|
    t.integer "content_id", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.integer "user_id"
    t.index ["content_id"], name: "index_content_views_on_content_id"
    t.index ["created_at"], name: "index_content_views_on_created_at"
    t.index ["user_id"], name: "index_content_views_on_user_id"
  end

  create_table "contents", force: :cascade do |t|
    t.string "api_video_id", null: false
    t.string "api_video_thumbnail_url"
    t.datetime "created_at", null: false
    t.integer "creation_id", null: false
    t.text "description"
    t.integer "duration_seconds"
    t.datetime "moderated_at"
    t.datetime "published_at"
    t.string "slug"
    t.string "status", default: "uploading", null: false
    t.string "title"
    t.datetime "updated_at", null: false
    t.integer "views_count", default: 0, null: false
    t.index ["api_video_id"], name: "index_contents_on_api_video_id", unique: true
    t.index ["creation_id", "slug"], name: "index_contents_on_creation_id_and_slug", unique: true
    t.index ["creation_id"], name: "index_contents_on_creation_id"
    t.index ["status"], name: "index_contents_on_status"
  end

  create_table "creations", force: :cascade do |t|
    t.string "bluesky_url"
    t.datetime "created_at", null: false
    t.text "description"
    t.string "facebook_url"
    t.string "instagram_url"
    t.string "linkedin_url"
    t.string "mastodon_url"
    t.string "primary_color"
    t.datetime "published_at"
    t.string "secondary_color"
    t.string "slug"
    t.string "title"
    t.datetime "updated_at", null: false
    t.integer "user_id", null: false
    t.index ["slug"], name: "index_creations_on_slug", unique: true
    t.index ["user_id"], name: "index_creations_on_user_id", unique: true
  end

  create_table "donation_widgets", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.integer "creation_id", null: false
    t.string "label", null: false
    t.integer "position", default: 0, null: false
    t.datetime "updated_at", null: false
    t.string "url", null: false
    t.index ["creation_id"], name: "index_donation_widgets_on_creation_id"
  end

  create_table "friendly_id_slugs", force: :cascade do |t|
    t.datetime "created_at"
    t.string "scope"
    t.string "slug", null: false
    t.integer "sluggable_id", null: false
    t.string "sluggable_type", limit: 50
    t.index ["slug", "sluggable_type", "scope"], name: "index_friendly_id_slugs_on_slug_and_sluggable_type_and_scope", unique: true
    t.index ["slug", "sluggable_type"], name: "index_friendly_id_slugs_on_slug_and_sluggable_type"
    t.index ["sluggable_type", "sluggable_id"], name: "index_friendly_id_slugs_on_sluggable_type_and_sluggable_id"
  end

  create_table "home_rail_items", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.integer "home_rail_id", null: false
    t.integer "item_id", null: false
    t.string "item_type", null: false
    t.integer "position", default: 0, null: false
    t.datetime "updated_at", null: false
    t.index ["home_rail_id"], name: "index_home_rail_items_on_home_rail_id"
    t.index ["item_type", "item_id"], name: "index_home_rail_items_on_item"
  end

  create_table "home_rails", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.integer "position", default: 0, null: false
    t.boolean "published", default: true, null: false
    t.string "title", null: false
    t.datetime "updated_at", null: false
    t.index ["position"], name: "index_home_rails_on_position"
  end

  create_table "playlist_items", force: :cascade do |t|
    t.integer "content_id", null: false
    t.datetime "created_at", null: false
    t.integer "playlist_id", null: false
    t.integer "position", default: 0, null: false
    t.datetime "updated_at", null: false
    t.index ["content_id"], name: "index_playlist_items_on_content_id"
    t.index ["playlist_id", "content_id"], name: "index_playlist_items_on_playlist_id_and_content_id", unique: true
    t.index ["playlist_id"], name: "index_playlist_items_on_playlist_id"
  end

  create_table "playlists", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.string "title", null: false
    t.datetime "updated_at", null: false
    t.integer "user_id", null: false
    t.string "visibility", default: "private", null: false
    t.index ["user_id"], name: "index_playlists_on_user_id"
    t.index ["visibility"], name: "index_playlists_on_visibility"
  end

  create_table "social_links", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.integer "creation_id", null: false
    t.string "kind", null: false
    t.string "label"
    t.integer "position", default: 0, null: false
    t.datetime "updated_at", null: false
    t.string "url", null: false
    t.index ["creation_id"], name: "index_social_links_on_creation_id"
  end

  create_table "thematiques", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.string "name", null: false
    t.string "slug", null: false
    t.datetime "updated_at", null: false
    t.index ["name"], name: "index_thematiques_on_name", unique: true
    t.index ["slug"], name: "index_thematiques_on_slug", unique: true
  end

  create_table "users", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.string "email", default: "", null: false
    t.string "encrypted_password", default: "", null: false
    t.datetime "remember_created_at"
    t.datetime "reset_password_sent_at"
    t.string "reset_password_token"
    t.string "role", default: "user", null: false
    t.datetime "updated_at", null: false
    t.string "username"
    t.index ["email"], name: "index_users_on_email", unique: true
    t.index ["reset_password_token"], name: "index_users_on_reset_password_token", unique: true
    t.index ["role"], name: "index_users_on_role"
    t.index ["username"], name: "index_users_on_username", unique: true
  end

  create_table "watch_progresses", force: :cascade do |t|
    t.integer "content_id", null: false
    t.datetime "created_at", null: false
    t.integer "duration_seconds"
    t.integer "position_seconds", default: 0, null: false
    t.datetime "updated_at", null: false
    t.integer "user_id", null: false
    t.index ["content_id"], name: "index_watch_progresses_on_content_id"
    t.index ["user_id", "content_id"], name: "index_watch_progresses_on_user_id_and_content_id", unique: true
    t.index ["user_id"], name: "index_watch_progresses_on_user_id"
  end

  add_foreign_key "active_storage_attachments", "active_storage_blobs", column: "blob_id"
  add_foreign_key "active_storage_variant_records", "active_storage_blobs", column: "blob_id"
  add_foreign_key "admin_action_logs", "users", column: "admin_id"
  add_foreign_key "content_thematiques", "contents"
  add_foreign_key "content_thematiques", "thematiques"
  add_foreign_key "content_views", "contents"
  add_foreign_key "content_views", "users"
  add_foreign_key "contents", "creations"
  add_foreign_key "creations", "users"
  add_foreign_key "donation_widgets", "creations"
  add_foreign_key "home_rail_items", "home_rails"
  add_foreign_key "playlist_items", "contents"
  add_foreign_key "playlist_items", "playlists"
  add_foreign_key "playlists", "users"
  add_foreign_key "social_links", "creations"
  add_foreign_key "watch_progresses", "contents"
  add_foreign_key "watch_progresses", "users"
end
