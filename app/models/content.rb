class Content < ApplicationRecord
  extend FriendlyId
  friendly_id :title, use: %i[slugged scoped], scope: :creation_id

  STATUSES = %w[uploading processing ready published disabled].freeze

  ALLOWED_STATUS_TRANSITIONS = {
    "uploading" => %w[processing],
    "processing" => %w[ready],
    "ready" => %w[published],
    "published" => %w[disabled],
    "disabled" => %w[published]
  }.freeze

  has_one_attached :thumbnail

  belongs_to :creation
  has_many :content_thematiques, dependent: :destroy
  has_many :thematiques, through: :content_thematiques
  has_many :playlist_items, dependent: :destroy
  has_many :playlists, through: :playlist_items
  has_many :watch_progresses, dependent: :destroy
  has_many :content_views, dependent: :destroy

  enum :status, STATUSES.index_by(&:itself), default: "uploading", validate: true

  validates :title, presence: true
  validates :api_video_id, presence: true, uniqueness: true
  validates :thematiques, presence: true, if: :published?

  validate :status_transition_must_be_allowed, if: :status_changed?, on: :update

  before_save :set_published_at, if: -> { status_changed? && published? }

  def should_generate_new_friendly_id?
    title_changed? || super
  end

  # Transitions a `processing` content to `ready` once api.video has finished
  # encoding it, filling in the duration and thumbnail returned by the API.
  def mark_ready_from_api_video!(video_data)
    return false unless processing?
    return false unless video_data.dig("assets", "hls").present?

    update!(
      status: "ready",
      duration_seconds: video_data["duration"] || duration_seconds,
      api_video_thumbnail_url: video_data.dig("assets", "thumbnail") || api_video_thumbnail_url
    )

    true
  end

  private

  def status_transition_must_be_allowed
    previous_status, _ = status_change
    return if previous_status.nil?

    allowed = ALLOWED_STATUS_TRANSITIONS.fetch(previous_status, [])
    return if allowed.include?(status)

    errors.add(:status, :invalid_transition, from: previous_status, to: status)
  end

  def set_published_at
    self.published_at ||= Time.current
  end
end
