# Univers customization (cf. SPECIFICATIONS.md §9, M3): banner, logo,
# avatar, colors, and the dedicated social network URLs. Social links and
# donation widgets are managed by their own controllers but rendered on
# this same page.
module CreatorSpace
  class CreationsController < BaseController
    def edit
      @creation = current_creation
      @social_link = @creation.social_links.build
      @donation_widget = @creation.donation_widgets.build
    end

    def update
      if current_creation.update(creation_params)
        redirect_to edit_creator_space_creation_path, notice: t(".success")
      else
        @creation = current_creation
        @social_link = @creation.social_links.build
        @donation_widget = @creation.donation_widgets.build
        render :edit, status: :unprocessable_content
      end
    end

    private

    def creation_params
      params.require(:creation).permit(
        :banner, :logo, :avatar, :primary_color, :secondary_color,
        :bluesky_url, :linkedin_url, :mastodon_url, :instagram_url, :facebook_url
      )
    end
  end
end
