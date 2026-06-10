class CreationsController < ApplicationController
  def show
    @creation = Creation.friendly.find(params[:creation_slug])

    canonical_path = creation_path(@creation.slug)
    if request.path != canonical_path
      redirect_to canonical_path, status: :moved_permanently
      return
    end

    @social_links = @creation.social_links.order(:position, :id)
    @donation_widgets = @creation.donation_widgets.order(:position, :id)
    @public_playlists = @creation.user.playlists.visibility_public.includes(playlist_items: :content)
    @published_contents = @creation.contents.published.order(published_at: :desc) if @public_playlists.empty?
    @watch_progresses = current_user ? current_user.watch_progresses.index_by(&:content_id) : {}
  end
end
