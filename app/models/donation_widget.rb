class DonationWidget < ApplicationRecord
  belongs_to :creation

  validates :label, presence: true
  validates :url, presence: true
end
