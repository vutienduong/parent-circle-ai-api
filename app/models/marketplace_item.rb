class MarketplaceItem < ApplicationRecord
  belongs_to :user

  # Validations
  validates :title, presence: true, length: { minimum: 5, maximum: 100 }
  validates :description, presence: true, length: { minimum: 10, maximum: 1000 }
  validates :price, presence: true, numericality: { greater_than: 0 }
  validates :category, presence: true, inclusion: { 
    in: ['clothes', 'toys', 'books', 'furniture', 'electronics', 'feeding', 'safety', 'other'] 
  }
  validates :condition, presence: true, inclusion: { 
    in: ['new', 'like_new', 'good', 'fair', 'poor'] 
  }

  # Serialize JSON fields
  serialize :images, coder: JSON

  # Scopes
  scope :available, -> { where(available: true) }
  scope :by_category, ->(category) { where(category: category) }
  scope :by_condition, ->(condition) { where(condition: condition) }
  scope :by_price_range, ->(min, max) { where(price: min..max) }
  scope :recent, -> { order(created_at: :desc) }
  scope :search, ->(term) { where('title ILIKE ? OR description ILIKE ?', "%#{term}%", "%#{term}%") }

  # Default values
  after_initialize :set_defaults

  def condition_label
    case condition
    when 'new' then 'Mới'
    when 'like_new' then 'Như mới'
    when 'good' then 'Tốt'
    when 'fair' then 'Khá'
    when 'poor' then 'Cũ'
    else condition
    end
  end

  def category_label
    case category
    when 'clothes' then 'Quần áo'
    when 'toys' then 'Đồ chơi'
    when 'books' then 'Sách'
    when 'furniture' then 'Nội thất'
    when 'electronics' then 'Điện tử'
    when 'feeding' then 'Đồ ăn dặm'
    when 'safety' then 'An toàn'
    when 'other' then 'Khác'
    else category
    end
  end

  def formatted_price
    "#{price.to_i.to_s.reverse.gsub(/(\d{3})(?=\d)/, '\\1,').reverse} VND"
  end

  private

  def set_defaults
    self.available = true if available.nil?
    self.images ||= []
  end
end
