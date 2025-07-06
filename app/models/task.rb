class Task < ApplicationRecord
  belongs_to :user

  # Validations
  validates :title, presence: true, length: { minimum: 3, maximum: 100 }
  validates :priority, presence: true, inclusion: { in: 1..5 }

  # Default values
  after_initialize :set_defaults

  scope :pending, -> { where(completed: false) }
  scope :completed, -> { where(completed: true) }
  scope :high_priority, -> { where(priority: 4..5) }
  scope :due_soon, -> { where('due_date <= ?', 3.days.from_now) }
  scope :priority_order, -> { order(priority: :desc, due_date: :asc) }

  private

  def set_defaults
    self.completed ||= false
    self.priority ||= 3
  end
end
