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
    # Les contenus publiés hors de toute playlist publique restent visibles,
    # dans une section « Derniers contenus » sous les playlists (sinon un
    # contenu publié mais non rangé disparaîtrait de la page).
    filed_content_ids = @public_playlists.flat_map { |playlist| playlist.playlist_items.map(&:content_id) }
    @published_contents = @creation.contents.published.where.not(id: filed_content_ids).order(published_at: :desc)
    @watch_progresses = current_user ? current_user.watch_progresses.index_by(&:content_id) : {}
  end
end
