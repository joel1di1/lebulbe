module Admin
  class DashboardController < BaseController
    def show
      @users_count = User.count
      @published_contents_count = Content.published.count
      @total_views = Content.sum(:views_count)
      @recent_published_contents = Content.published.order(published_at: :desc).limit(10)
    end
  end
end
