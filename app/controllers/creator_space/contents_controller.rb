# Creator-facing CRUD for Contents (cf. SPECIFICATIONS.md §9, M3): upload,
# metadata editing, thumbnail, publish/unpublish toggle and deletion.
module CreatorSpace
  class ContentsController < BaseController
    before_action :set_content, only: %i[edit update destroy publish unpublish uploaded]

    def index
      @contents = current_creation.contents.order(created_at: :desc)
    end

    def new
      @content = current_creation.contents.build
      @thematiques = Thematique.order(:name)
    end

    def create
      @content = current_creation.contents.build(content_params)

      if @content.title.blank?
        @content.valid?
        @thematiques = Thematique.order(:name)
        return render :new, status: :unprocessable_entity
      end

      video = VideoProvider.new.create_video(title: @content.title, description: @content.description.presence)
      @content.api_video_id = video.fetch("videoId")

      if @content.save
        redirect_to edit_creator_space_content_path(@content), notice: t(".success")
      else
        delete_remote_video(@content.api_video_id)
        @thematiques = Thematique.order(:name)
        render :new, status: :unprocessable_entity
      end
    end

    def edit
      @thematiques = Thematique.order(:name)
      @upload_token = VideoProvider.new.create_upload_token(video_id: @content.api_video_id)["token"] if @content.uploading?
    end

    def update
      if @content.update(content_params)
        redirect_to edit_creator_space_content_path(@content), notice: t(".success")
      else
        @thematiques = Thematique.order(:name)
        render :edit, status: :unprocessable_entity
      end
    end

    def destroy
      delete_remote_video(@content.api_video_id)
      @content.destroy
      redirect_to creator_space_contents_path, notice: t(".success")
    end

    # Called by the browser once the direct upload to api.video has completed,
    # transitioning the content from `uploading` to `processing`. Also enqueues
    # the polling job as a fallback to the api.video webhook.
    def uploaded
      if @content.uploading?
        @content.update!(status: "processing")
        PollVideoStatusJob.perform_later
      end

      head :ok
    end

    def publish
      if @content.update(status: "published")
        redirect_to creator_space_contents_path, notice: t(".success")
      else
        redirect_to creator_space_contents_path, alert: @content.errors.full_messages.to_sentence
      end
    end

    def unpublish
      @content.update!(status: "disabled")
      redirect_to creator_space_contents_path, notice: t(".success")
    end

    private

    def set_content
      @content = current_creation.contents.friendly.find(params[:id])
    end

    def content_params
      params.require(:content).permit(:title, :description, :thumbnail, thematique_ids: [])
    end

    def delete_remote_video(api_video_id)
      VideoProvider.new.delete_video(api_video_id)
    rescue VideoProvider::Error => e
      Rails.logger.error("#{self.class}##{action_name}: api.video error for video #{api_video_id}: #{e.message}")
    end
  end
end
