class CreateWatchProgresses < ActiveRecord::Migration[8.1]
  def change
    create_table :watch_progresses do |t|
      t.references :user, null: false, foreign_key: true
      t.references :content, null: false, foreign_key: true
      t.integer :position_seconds, null: false, default: 0
      t.integer :duration_seconds

      t.timestamps
    end

    add_index :watch_progresses, [ :user_id, :content_id ], unique: true
  end
end
