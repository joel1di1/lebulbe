# Shared authorization for the admin backoffice (cf. SPECIFICATIONS.md §6.6,
# M6): only signed-in users with the `admin` role can access /admin.
module Admin
  class BaseController < ApplicationController
    before_action :authenticate_user!
    before_action :require_admin!

    private

    def require_admin!
      return if current_user.admin?

      redirect_to root_path, alert: t("lebulbe.admin.access_denied")
    end

    def log_admin_action(action, target:, metadata: {})
      AdminActionLog.create!(admin: current_user, action: action, target: target, metadata: metadata.to_json)
    end
  end
end
