class WatchProgressesController < ApplicationController
  before_action :authenticate_user!

  def create
    watch_progress = current_user.watch_progresses.find_or_initialize_by(content_id: watch_progress_params[:content_id])
    watch_progress.position_seconds = watch_progress_params[:position_seconds]

    if watch_progress.save
      head :ok
    else
      head :unprocessable_content
    end
  end

  private

  def watch_progress_params
    params.require(:watch_progress).permit(:content_id, :position_seconds)
  end
end
