class Creation < ApplicationRecord
  extend FriendlyId
  friendly_id :title, use: %i[slugged history]

  has_one_attached :banner
  has_one_attached :logo
  has_one_attached :avatar

  belongs_to :user
  has_many :contents, dependent: :destroy
  has_many :social_links, dependent: :destroy
  has_many :donation_widgets, dependent: :destroy

  validates :title, presence: true
  validates :user_id, uniqueness: true

  def should_generate_new_friendly_id?
    title_changed? || super
  end
end
