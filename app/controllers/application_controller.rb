class ApplicationController < ActionController::Base
  # Only allow modern browsers supporting webp images, web push, badges, import maps, CSS nesting, and CSS :has.
  allow_browser versions: :modern

  # Changes to the importmap will invalidate the etag for HTML responses
  stale_when_importmap_changes

  before_action :configure_permitted_parameters, if: :devise_controller?

  helper_method :impersonator

  protected

  # L'admin dont l'identité réelle est conservée pendant un
  # « Se connecter en tant que » (cf. Admin::ImpersonationsController).
  def impersonator
    return nil if session[:impersonator_id].blank?

    @impersonator ||= User.find_by(id: session[:impersonator_id], role: "admin")
  end

  def configure_permitted_parameters
    devise_parameter_sanitizer.permit(:sign_up, keys: %i[username])
    devise_parameter_sanitizer.permit(:account_update, keys: %i[username avatar banner])
  end
end
