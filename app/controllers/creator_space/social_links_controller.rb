# Manages a Création's "sites web / autres liens" list (cf. SPECIFICATIONS.md
# §9, M3). Always redirects back to the univers page (Mon univers).
module CreatorSpace
  class SocialLinksController < BaseController
    include Reorderable

    before_action :set_social_link, only: %i[destroy move_up move_down]

    def create
      social_link = current_creation.social_links.build(social_link_params)
      social_link.position = (current_creation.social_links.maximum(:position) || -1) + 1

      if social_link.save
        redirect_to edit_creator_space_creation_path, notice: t(".success")
      else
        redirect_to edit_creator_space_creation_path, alert: social_link.errors.full_messages.to_sentence
      end
    end

    def destroy
      @social_link.destroy
      redirect_to edit_creator_space_creation_path, notice: t(".success")
    end

    def move_up
      move_position(@social_link, -1, scope: current_creation.social_links)
      redirect_to edit_creator_space_creation_path
    end

    def move_down
      move_position(@social_link, 1, scope: current_creation.social_links)
      redirect_to edit_creator_space_creation_path
    end

    private

    def set_social_link
      @social_link = current_creation.social_links.find(params[:id])
    end

    def social_link_params
      params.require(:social_link).permit(:kind, :label, :url)
    end
  end
end
