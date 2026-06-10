class CreateHomeRails < ActiveRecord::Migration[8.1]
  def change
    create_table :home_rails do |t|
      t.string :title, null: false
      t.integer :position, null: false, default: 0
      t.boolean :published, null: false, default: true

      t.timestamps
    end

    add_index :home_rails, :position
  end
end
