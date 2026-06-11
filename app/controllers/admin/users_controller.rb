# Cf. SPECIFICATIONS.md §6.6 (M6) : promotion d'un utilisateur en créateur
# (création/republication de sa Création), désactivation (dépublication de
# sa Création) et attribution des rôles user/creator/admin.
module Admin
  class UsersController < BaseController
    def index
      @users = User.order(:username)
    end

    def update_role
      user = User.find(params[:id])
      new_role = params[:role]

      if user == current_user
        redirect_to admin_users_path, alert: t("lebulbe.admin.users.cannot_change_own_role")
        return
      end

      unless User.roles.key?(new_role)
        redirect_to admin_users_path, alert: t("lebulbe.admin.users.invalid_role")
        return
      end

      previous_role = user.role
      user.role = new_role
      user.save!
      sync_creation_with_role(user, previous_role: previous_role, new_role: new_role)

      log_admin_action("user.role_changed", target: user, metadata: { from: previous_role, to: new_role })

      redirect_to admin_users_path, notice: t(".success")
    end

    private

    def sync_creation_with_role(user, previous_role:, new_role:)
      if new_role == "creator" && previous_role != "creator"
        if user.creation.present?
          user.creation.update!(published_at: Time.current)
        else
          user.create_creation!(title: user.username, published_at: Time.current)
        end
      elsif previous_role == "creator" && new_role != "creator"
        user.creation&.update!(published_at: nil)
      end
    end
  end
end
