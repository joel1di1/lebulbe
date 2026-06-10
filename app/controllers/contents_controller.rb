class ContentsController < ApplicationController
  def show
    @creation = Creation.friendly.find(params[:creation_slug])
    @content = @creation.contents.friendly.find(params[:content_slug])

    canonical_path = content_path(@creation.slug, @content.slug)
    return unless request.path != canonical_path

    redirect_to canonical_path, status: :moved_permanently
  end
end
