class CreateContents < ActiveRecord::Migration[8.1]
  def change
    create_table :contents do |t|
      t.references :creation, null: false, foreign_key: true
      t.string :api_video_id, null: false
      t.string :title
      t.text :description
      t.string :slug
      t.integer :duration_seconds
      t.string :status, null: false, default: "uploading"
      t.datetime :published_at
      t.integer :views_count, null: false, default: 0
      t.string :api_video_thumbnail_url

      t.timestamps
    end

    add_index :contents, :api_video_id, unique: true
    add_index :contents, [ :creation_id, :slug ], unique: true
    add_index :contents, :status
  end
end
