class AddModeratedAtToContents < ActiveRecord::Migration[8.1]
  def change
    add_column :contents, :moderated_at, :datetime
  end
end
