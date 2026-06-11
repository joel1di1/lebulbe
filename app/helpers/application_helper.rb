module ApplicationHelper
  def visible?(item)
    case item
    when Content
      item.published?
    when Playlist
      item.visibility_public?
    else
      false
    end
  end

  def gravatar_url(user, size: 160)
    hash = Digest::MD5.hexdigest(user.email.strip.downcase)
    "https://www.gravatar.com/avatar/#{hash}?s=#{size}&d=identicon"
  end

  def format_duration(seconds)
    return if seconds.blank?

    total_seconds = seconds.to_i
    minutes, secs = total_seconds.divmod(60)
    hours, minutes = minutes.divmod(60)

    if hours.positive?
      format("%d:%02d:%02d", hours, minutes, secs)
    else
      format("%d:%02d", minutes, secs)
    end
  end
end
