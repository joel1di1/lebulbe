class CreateHomeRailItems < ActiveRecord::Migration[8.1]
  def change
    create_table :home_rail_items do |t|
      t.references :home_rail, null: false, foreign_key: true
      t.references :item, polymorphic: true, null: false
      t.integer :position, null: false, default: 0

      t.timestamps
    end
  end
end
