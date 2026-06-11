class PagesController < ApplicationController
  def home
    @home_rails = HomeRail.where(published: true).order(:position).includes(home_rail_items: :item)
    @creations = Creation.where.not(published_at: nil).where("published_at <= ?", Time.current).includes(:user).order(:title)
    @watch_progresses = current_user ? current_user.watch_progresses.index_by(&:content_id) : {}
  end

  def concept
  end

  def evenements
  end

  def mentions_legales
  end

  def confidentialite
  end
end
