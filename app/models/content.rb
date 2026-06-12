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
  has_many :home_rail_items, as: :item, dependent: :destroy

  enum :status, STATUSES.index_by(&:itself), default: "uploading", validate: true

  scope :published_publicly, -> { where(status: "published") }

  # Contenus qu'un utilisateur peut mettre en playlist : tout contenu publié,
  # plus ses propres contenus prêts (un créateur prépare ses playlists avant
  # publication).
  def self.addable_to_playlists_by(user)
    creation = user&.creation
    return published_publicly if creation.nil?

    published_publicly.or(where(creation: creation, status: %w[ready published]))
  end

  validates :title, presence: true
  validates :api_video_id, presence: true, uniqueness: true
  validates :thematiques, presence: true, if: :published?

  validate :status_transition_must_be_allowed, if: :status_changed?, on: :update
  validate :moderated_content_cannot_be_republished, if: -> { status_changed? && published? }

  before_save :set_published_at, if: -> { status_changed? && published? }

  def should_generate_new_friendly_id?
    title_changed? || super
  end

  # Transitions a `processing` content to `ready` once api.video has finished
  # encoding it, filling in the duration and thumbnail returned by the API.
  def mark_ready_from_api_video!(video_data)
    return false unless processing?
    return false unless video_data["playable"]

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

  # Un contenu désactivé par la modération (moderated_at) ne peut être
  # republié que par un admin (qui efface moderated_at dans la même mise à
  # jour) — jamais par le créateur via publier/dépublier.
  def moderated_content_cannot_be_republished
    errors.add(:status, :moderated) if moderated_at.present?
  end
end
