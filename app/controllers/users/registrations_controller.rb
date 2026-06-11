module Users
  # Cf. SPECIFICATIONS.md §6.4 (RGPD) : un compte créateur ne peut pas être
  # auto-supprimé (cela emporterait sa Création publique, ses contenus et
  # leurs vidéos api.video) ; il doit contacter l'équipe.
  class RegistrationsController < Devise::RegistrationsController
    def destroy
      if resource.creator?
        redirect_to edit_user_registration_path, alert: t("lebulbe.account_deletion.creator_blocked")
        return
      end

      super
    end
  end
end
