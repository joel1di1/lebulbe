class CreateAdminActionLogs < ActiveRecord::Migration[8.1]
  def change
    create_table :admin_action_logs do |t|
      t.references :admin, null: false, foreign_key: { to_table: :users }
      t.string :action, null: false
      t.references :target, polymorphic: true, null: false
      t.text :metadata

      t.timestamps
    end

    add_index :admin_action_logs, :created_at
  end
end
