# Fin de l'usurpation d'identité (« Se connecter en tant que ») : reconnecte
# l'admin d'origine. Volontairement hors de Admin::BaseController, car pendant
# l'usurpation current_user n'a pas le rôle admin.
class ImpersonationsController < ApplicationController
  before_action :authenticate_user!

  def destroy
    admin = impersonator

    if admin.nil?
      session.delete(:impersonator_id)
      redirect_to root_path
      return
    end

    AdminActionLog.create!(admin: admin, action: "user.impersonation_ended", target: current_user, metadata: "{}")
    bypass_sign_in(admin)
    session.delete(:impersonator_id)

    redirect_to admin_users_path, notice: t(".success")
  end
end
