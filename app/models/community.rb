class Community < ApplicationRecord
  # Associations
  has_many :posts, dependent: :destroy
  has_many :community_memberships, dependent: :destroy
  has_many :users, through: :community_memberships

  # Validations
  validates :name, presence: true, length: { minimum: 3, maximum: 100 }
  validates :description, presence: true, length: { minimum: 10, maximum: 500 }
  validates :location, presence: true
  validates :category, presence: true, inclusion: { in: %w[general sleep_training nutrition activities education health] }

  scope :by_location, ->(location) { where(location: location) }
  scope :by_category, ->(category) { where(category: category) }
end
