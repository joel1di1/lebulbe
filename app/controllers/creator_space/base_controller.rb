# Shared authorization for the creator space (cf. SPECIFICATIONS.md §9, M3):
# only signed-in users with the `creator` role and a `Creation` may manage
# their content, univers, donations, playlists and dashboard.
module CreatorSpace
  class BaseController < ApplicationController
    before_action :authenticate_user!
    before_action :require_creator!

    helper_method :current_creation

    private

    def require_creator!
      return if current_user.creator? && current_user.creation.present?

      redirect_to root_path, alert: t("lebulbe.creator_space.access_denied")
    end

    def current_creation
      @current_creation ||= current_user.creation
    end
  end
end
