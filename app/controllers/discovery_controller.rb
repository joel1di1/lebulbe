class DiscoveryController < ApplicationController
  def surprise
    content = unwatched_published_contents.order(Arel.sql("RANDOM()")).first
    content ||= Content.published.order(Arel.sql("RANDOM()")).first

    if content
      redirect_to content_path(content.creation.slug, content.slug)
    else
      redirect_to root_path, alert: t("lebulbe.discovery.no_content")
    end
  end

  private

  def unwatched_published_contents
    scope = Content.published
    return scope unless current_user

    scope.where.not(id: current_user.watch_progresses.select(:content_id))
  end
end
