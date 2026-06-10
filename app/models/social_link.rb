class SocialLink < ApplicationRecord
  belongs_to :creation

  enum :kind, { website: "website", other: "other" }, validate: true

  validates :url, presence: true
end
