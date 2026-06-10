class CreateContentThematiques < ActiveRecord::Migration[8.1]
  def change
    create_table :content_thematiques do |t|
      t.references :content, null: false, foreign_key: true
      t.references :thematique, null: false, foreign_key: true

      t.timestamps
    end

    add_index :content_thematiques, [ :content_id, :thematique_id ], unique: true
  end
end
