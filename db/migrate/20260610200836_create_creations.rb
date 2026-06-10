class CreateCreations < ActiveRecord::Migration[8.1]
  def change
    create_table :creations do |t|
      t.references :user, null: false, foreign_key: true, index: { unique: true }
      t.string :title
      t.text :description
      t.string :slug
      t.datetime :published_at
      t.string :primary_color
      t.string :secondary_color
      t.string :bluesky_url
      t.string :linkedin_url
      t.string :mastodon_url
      t.string :instagram_url
      t.string :facebook_url

      t.timestamps
    end

    add_index :creations, :slug, unique: true
  end
end
