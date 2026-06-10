# Manages a Création's donation widgets (cf. SPECIFICATIONS.md §9, M3).
# Always redirects back to the univers page (Mon univers).
module CreatorSpace
  class DonationWidgetsController < BaseController
    include Reorderable

    before_action :set_donation_widget, only: %i[update destroy move_up move_down]

    def create
      donation_widget = current_creation.donation_widgets.build(donation_widget_params)
      donation_widget.position = (current_creation.donation_widgets.maximum(:position) || -1) + 1

      if donation_widget.save
        redirect_to edit_creator_space_creation_path, notice: t(".success")
      else
        redirect_to edit_creator_space_creation_path, alert: donation_widget.errors.full_messages.to_sentence
      end
    end

    def update
      if @donation_widget.update(donation_widget_params)
        redirect_to edit_creator_space_creation_path, notice: t(".success")
      else
        redirect_to edit_creator_space_creation_path, alert: @donation_widget.errors.full_messages.to_sentence
      end
    end

    def destroy
      @donation_widget.destroy
      redirect_to edit_creator_space_creation_path, notice: t(".success")
    end

    def move_up
      move_position(@donation_widget, -1, scope: current_creation.donation_widgets)
      redirect_to edit_creator_space_creation_path
    end

    def move_down
      move_position(@donation_widget, 1, scope: current_creation.donation_widgets)
      redirect_to edit_creator_space_creation_path
    end

    private

    def set_donation_widget
      @donation_widget = current_creation.donation_widgets.find(params[:id])
    end

    def donation_widget_params
      params.require(:donation_widget).permit(:label, :url)
    end
  end
end
