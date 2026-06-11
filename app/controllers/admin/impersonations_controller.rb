# « Se connecter en tant que » : un admin emprunte l'identité d'un
# utilisateur pour voir le site comme lui. L'identité réelle est conservée en
# session (impersonator_id) et le retour se fait via ImpersonationsController.
module Admin
  class ImpersonationsController < BaseController
    def create
      user = User.find(params[:id])

      if user.admin?
        redirect_to admin_users_path, alert: t(".cannot_impersonate_admin")
        return
      end

      admin = current_user
      log_admin_action("user.impersonation_started", target: user)
      bypass_sign_in(user)
      session[:impersonator_id] = admin.id

      redirect_to root_path, notice: t(".success", username: user.username)
    end
  end
end
