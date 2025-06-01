class MarketplaceItem < ApplicationRecord
  belongs_to :user

  # Validations
  validates :title, presence: true, length: { minimum: 5, maximum: 100 }
  validates :description, presence: true, length: { minimum: 10, maximum: 1000 }
  validates :price, presence: true, numericality: { greater_than: 0 }
  validates :category, presence: true, inclusion: { in: %w[strollers toys clothing furniture books safety_gear feeding] }
  validates :condition, presence: true, inclusion: { in: %w[new like_new good fair] }

  scope :by_category, ->(category) { where(category: category) }
  scope :by_condition, ->(condition) { where(condition: condition) }
  scope :price_range, ->(min, max) { where(price: min..max) }
  scope :recent, -> { order(created_at: :desc) }
end
