# Gestion des éléments (Contenu ou Playlist) d'un rail de la home (cf.
# SPECIFICATIONS.md §6.6, M6).
module Admin
  class HomeRailItemsController < BaseController
    include Reorderable

    before_action :set_home_rail
    before_action :set_home_rail_item, only: %i[destroy move_up move_down]

    def create
      item = find_item

      if item.nil?
        redirect_to edit_admin_home_rail_path(@home_rail.id), alert: t(".invalid_item")
        return
      end

      home_rail_item = @home_rail.home_rail_items.build(item: item)
      home_rail_item.position = (@home_rail.home_rail_items.maximum(:position) || -1) + 1

      if home_rail_item.save
        log_admin_action("home_rail_item.created", target: @home_rail, metadata: { item_type: item.class.name, item_id: item.id })
        redirect_to edit_admin_home_rail_path(@home_rail.id), notice: t(".success")
      else
        redirect_to edit_admin_home_rail_path(@home_rail.id), alert: home_rail_item.errors.full_messages.to_sentence
      end
    end

    def destroy
      log_admin_action("home_rail_item.destroyed", target: @home_rail, metadata: { item_type: @home_rail_item.item_type, item_id: @home_rail_item.item_id })
      @home_rail_item.destroy
      redirect_to edit_admin_home_rail_path(@home_rail.id), notice: t(".success")
    end

    def move_up
      move_position(@home_rail_item, -1, scope: @home_rail.home_rail_items)
      redirect_to edit_admin_home_rail_path(@home_rail.id)
    end

    def move_down
      move_position(@home_rail_item, 1, scope: @home_rail.home_rail_items)
      redirect_to edit_admin_home_rail_path(@home_rail.id)
    end

    private

    def set_home_rail
      @home_rail = HomeRail.find(params[:home_rail_id])
    end

    def set_home_rail_item
      @home_rail_item = @home_rail.home_rail_items.find(params[:id])
    end

    def find_item
      item_type = params.dig(:home_rail_item, :item_type)
      item_id = params.dig(:home_rail_item, :item_id)
      return nil unless %w[Content Playlist].include?(item_type)

      item_type.constantize.find_by(id: item_id)
    end
  end
end
