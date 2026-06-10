class Thematique < ApplicationRecord
  extend FriendlyId
  friendly_id :name, use: :slugged

  has_many :content_thematiques, dependent: :destroy
  has_many :contents, through: :content_thematiques

  validates :name, presence: true, uniqueness: true

  def should_generate_new_friendly_id?
    name_changed? || super
  end
end
