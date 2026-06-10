class ContentThematique < ApplicationRecord
  belongs_to :content
  belongs_to :thematique

  validates :thematique_id, uniqueness: { scope: :content_id }
end
