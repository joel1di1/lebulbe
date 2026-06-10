class CreatePlaylists < ActiveRecord::Migration[8.1]
  def change
    create_table :playlists do |t|
      t.references :user, null: false, foreign_key: true
      t.string :title, null: false
      t.string :visibility, null: false, default: "private"

      t.timestamps
    end

    add_index :playlists, :visibility
  end
end
