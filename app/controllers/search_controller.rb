class SearchController < ApplicationController
  def index
    @query = params[:q].to_s.strip

    if @query.present?
      pattern = "%#{ActiveRecord::Base.sanitize_sql_like(@query)}%"
      @contents = Content.published.where("title LIKE ? OR description LIKE ?", pattern, pattern).order(:title)
      @creations = Creation.where.not(published_at: nil).where("published_at <= ?", Time.current)
                            .where("title LIKE ? OR description LIKE ?", pattern, pattern).includes(:user).order(:title)
    else
      @contents = Content.none
      @creations = Creation.none
    end

    @watch_progresses = current_user ? current_user.watch_progresses.index_by(&:content_id) : {}
  end
end
