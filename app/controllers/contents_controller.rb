class ContentsController < ApplicationController
  def show
    @creation = Creation.friendly.find(params[:creation_slug])
    @content = @creation.contents.friendly.find(params[:content_slug])

    canonical_path = content_path(@creation.slug, @content.slug)
    if request.path != canonical_path
      redirect_to canonical_path, status: :moved_permanently
      return
    end

    @resume_at = current_user&.watch_progresses&.find_by(content: @content)&.position_seconds || 0
  end
end
