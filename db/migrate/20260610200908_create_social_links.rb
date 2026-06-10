class CreateSocialLinks < ActiveRecord::Migration[8.1]
  def change
    create_table :social_links do |t|
      t.references :creation, null: false, foreign_key: true
      t.string :kind, null: false
      t.string :label
      t.string :url, null: false
      t.integer :position, null: false, default: 0

      t.timestamps
    end
  end
end
