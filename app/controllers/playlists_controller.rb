# Playlist CRUD shared by every signed-in user (cf. SPECIFICATIONS.md §9, M3
# decision: built once under /mes-playlists, reused by creators for their
# Création's public playlists and later for "add to playlist" popups).
class PlaylistsController < ApplicationController
  before_action :authenticate_user!
  before_action :set_playlist, only: %i[edit update destroy]

  def index
    @playlists = current_user.playlists.order(:title)
  end

  def new
    @playlist = current_user.playlists.build
  end

  def create
    @playlist = current_user.playlists.build(playlist_params)

    if @playlist.save
      add_initial_content(@playlist)
      redirect_back fallback_location: playlists_path, notice: t(".success")
    else
      render :new, status: :unprocessable_content
    end
  end

  def edit
    @available_contents = available_contents
  end

  def update
    if @playlist.update(playlist_params)
      redirect_to playlists_path, notice: t(".success")
    else
      @available_contents = available_contents
      render :edit, status: :unprocessable_content
    end
  end

  def destroy
    @playlist.destroy
    redirect_to playlists_path, notice: t(".success")
  end

  private

  def set_playlist
    @playlist = current_user.playlists.find(params[:id])
  end

  def playlist_params
    params.require(:playlist).permit(:title, :visibility)
  end

  def available_contents
    return Content.none unless current_user.creator? && current_user.creation.present?

    current_user.creation.contents.where(status: %w[ready published]).order(:title) - @playlist.contents
  end

  def add_initial_content(playlist)
    content = Content.addable_to_playlists_by(current_user).find_by(id: params[:content_id])
    return if content.nil?

    playlist.playlist_items.create!(content: content, position: 0)
  end
end
