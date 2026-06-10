class User < ApplicationRecord
  # Include default devise modules. Others available are:
  # :confirmable, :lockable, :timeoutable, :trackable and :omniauthable
  devise :database_authenticatable, :registerable,
         :recoverable, :rememberable, :validatable

  has_one_attached :avatar
  has_one_attached :banner

  has_one :creation, dependent: :destroy
  has_many :playlists, dependent: :destroy
  has_many :watch_progresses, dependent: :destroy
  has_many :content_views, dependent: :nullify
  has_many :admin_action_logs, foreign_key: :admin_id, inverse_of: :admin, dependent: :restrict_with_error

  enum :role, { user: "user", creator: "creator", admin: "admin" }, default: "user", validate: true

  validates :username, presence: true, uniqueness: true,
            format: { with: /\A[a-z0-9_-]+\z/, message: :invalid_username }
end
