class CreateDonationWidgets < ActiveRecord::Migration[8.1]
  def change
    create_table :donation_widgets do |t|
      t.references :creation, null: false, foreign_key: true
      t.string :label, null: false
      t.string :url, null: false
      t.integer :position, null: false, default: 0

      t.timestamps
    end
  end
end
