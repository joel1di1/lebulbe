# Modération a posteriori (cf. SPECIFICATIONS.md §6.6, M6) : liste des
# contenus récemment publiés, désactivation avec motif, réactivation.
module Admin
  class ContentsController < BaseController
    def index
      @contents = Content.where(status: %w[published disabled]).includes(:creation).order(published_at: :desc).limit(50)
    end

    def disable
      content = Content.find(params[:id])
      reason = params[:reason].to_s.strip

      if reason.blank?
        redirect_to admin_contents_path, alert: t(".reason_required")
        return
      end

      content.update!(status: "disabled", moderated_at: Time.current)
      log_admin_action("content.disabled", target: content, metadata: { reason: reason })

      redirect_to admin_contents_path, notice: t(".success")
    end

    def enable
      content = Content.find(params[:id])
      content.update!(status: "published", moderated_at: nil)
      log_admin_action("content.enabled", target: content)

      redirect_to admin_contents_path, notice: t(".success")
    end
  end
end
