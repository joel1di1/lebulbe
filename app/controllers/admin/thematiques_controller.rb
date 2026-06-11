# CRUD des thématiques (cf. SPECIFICATIONS.md §6.6, M6).
module Admin
  class ThematiquesController < BaseController
    before_action :set_thematique, only: %i[edit update destroy]

    def index
      @thematiques = Thematique.left_joins(:contents).select("thematiques.*, COUNT(contents.id) AS contents_count").group("thematiques.id").order(:name)
    end

    def new
      @thematique = Thematique.new
    end

    def create
      @thematique = Thematique.new(thematique_params)

      if @thematique.save
        log_admin_action("thematique.created", target: @thematique, metadata: { name: @thematique.name })
        redirect_to admin_thematiques_path, notice: t(".success")
      else
        render :new, status: :unprocessable_content
      end
    end

    def edit
    end

    def update
      if @thematique.update(thematique_params)
        log_admin_action("thematique.updated", target: @thematique, metadata: { name: @thematique.name })
        redirect_to admin_thematiques_path, notice: t(".success")
      else
        render :edit, status: :unprocessable_content
      end
    end

    def destroy
      log_admin_action("thematique.destroyed", target: @thematique, metadata: { name: @thematique.name })
      @thematique.destroy
      redirect_to admin_thematiques_path, notice: t(".success")
    end

    private

    def set_thematique
      @thematique = Thematique.find(params[:id])
    end

    def thematique_params
      params.require(:thematique).permit(:name)
    end
  end
end
