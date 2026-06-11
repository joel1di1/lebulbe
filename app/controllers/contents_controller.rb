class ContentsController < ApplicationController
  def show
    @creation = Creation.friendly.find(params[:creation_slug])
    # Seuls les contenus publiés sont visibles publiquement (un contenu
    # dépublié ou désactivé par la modération ne doit plus être accessible
    # par son URL).
    @content = @creation.contents.published.friendly.find(params[:content_slug])

    canonical_path = content_path(@creation.slug, @content.slug)
    if request.path != canonical_path
      redirect_to canonical_path, status: :moved_permanently
      return
    end

    @resume_at = current_user&.watch_progresses&.find_by(content: @content)&.position_seconds || 0
  end
end
