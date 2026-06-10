class CreateContentViews < ActiveRecord::Migration[8.1]
  def change
    create_table :content_views do |t|
      t.references :content, null: false, foreign_key: true
      t.references :user, foreign_key: true

      t.timestamps
    end

    add_index :content_views, :created_at
  end
end
