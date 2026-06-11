# Gestion des rails de la page d'accueil (cf. SPECIFICATIONS.md §6.6, M6) :
# CRUD, ordre d'affichage et publication.
module Admin
  class HomeRailsController < BaseController
    include Reorderable

    before_action :set_home_rail, only: %i[edit update destroy move_up move_down toggle_published]

    def index
      @home_rails = HomeRail.order(:position, :id)
    end

    def new
      @home_rail = HomeRail.new
    end

    def create
      @home_rail = HomeRail.new(home_rail_params)
      @home_rail.position = (HomeRail.maximum(:position) || -1) + 1

      if @home_rail.save
        log_admin_action("home_rail.created", target: @home_rail, metadata: { title: @home_rail.title })
        redirect_to admin_home_rails_path, notice: t(".success")
      else
        render :new, status: :unprocessable_content
      end
    end

    def edit
      @available_contents = Content.published.order(:title)
      @available_playlists = Playlist.visibility_public.order(:title)
    end

    def update
      if @home_rail.update(home_rail_params)
        log_admin_action("home_rail.updated", target: @home_rail, metadata: { title: @home_rail.title })
        redirect_to admin_home_rails_path, notice: t(".success")
      else
        @available_contents = Content.published.order(:title)
        @available_playlists = Playlist.visibility_public.order(:title)
        render :edit, status: :unprocessable_content
      end
    end

    def destroy
      log_admin_action("home_rail.destroyed", target: @home_rail, metadata: { title: @home_rail.title })
      @home_rail.destroy
      redirect_to admin_home_rails_path, notice: t(".success")
    end

    def move_up
      move_position(@home_rail, -1, scope: HomeRail.all)
      redirect_to admin_home_rails_path
    end

    def move_down
      move_position(@home_rail, 1, scope: HomeRail.all)
      redirect_to admin_home_rails_path
    end

    def toggle_published
      @home_rail.update!(published: !@home_rail.published)
      log_admin_action("home_rail.published_toggled", target: @home_rail, metadata: { published: @home_rail.published })
      redirect_to admin_home_rails_path
    end

    private

    def set_home_rail
      @home_rail = HomeRail.find(params[:id])
    end

    def home_rail_params
      params.require(:home_rail).permit(:title)
    end
  end
end
