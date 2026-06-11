class ProfilesController < ApplicationController
  def show
    @user = User.find_by!(username: params[:username])

    # The public view of a creator's profile *is* their Création (§ Grands principes).
    if @user.creator? && @user.creation.present?
      redirect_to creation_path(@user.creation.slug)
      return
    end

    @public_playlists = @user.playlists.visibility_public.includes(playlist_items: { content: :creation }).order(:created_at)
    @watch_progresses = current_user ? current_user.watch_progresses.index_by(&:content_id) : {}

    return unless current_user == @user

    history = @user.watch_progresses.includes(content: :creation).order(updated_at: :desc)
    @watch_history = history.select { |watch_progress| watch_progress.content.present? }
    @in_progress = @watch_history.select do |watch_progress|
      watch_progress.content.duration_seconds.to_i.positive? && watch_progress.position_seconds < watch_progress.content.duration_seconds
    end
  end
end
