module CreatorSpace
  class DashboardController < BaseController
    def show
      @contents = current_creation.contents.order(created_at: :desc)
      @total_views = @contents.sum(:views_count)
      @published_count = @contents.where(status: "published").count
    end
  end
end
