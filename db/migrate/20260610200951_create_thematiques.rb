class CreateThematiques < ActiveRecord::Migration[8.1]
  def change
    create_table :thematiques do |t|
      t.string :name, null: false
      t.string :slug, null: false

      t.timestamps
    end

    add_index :thematiques, :name, unique: true
    add_index :thematiques, :slug, unique: true
  end
end
