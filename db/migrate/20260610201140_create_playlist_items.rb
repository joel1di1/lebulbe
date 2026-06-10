class CreatePlaylistItems < ActiveRecord::Migration[8.1]
  def change
    create_table :playlist_items do |t|
      t.references :playlist, null: false, foreign_key: true
      t.references :content, null: false, foreign_key: true
      t.integer :position, null: false, default: 0

      t.timestamps
    end

    add_index :playlist_items, [ :playlist_id, :content_id ], unique: true
  end
end
