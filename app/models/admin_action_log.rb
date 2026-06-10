class AdminActionLog < ApplicationRecord
  belongs_to :admin, class_name: "User", inverse_of: :admin_action_logs
  belongs_to :target, polymorphic: true

  validates :action, presence: true
end
