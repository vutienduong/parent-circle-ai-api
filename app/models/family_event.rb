class FamilyEvent < ApplicationRecord
  belongs_to :user

  # Validations
  validates :title, presence: true, length: { minimum: 3, maximum: 100 }
  validates :start_time, presence: true
  validates :end_time, presence: true
  validate :end_time_after_start_time

  scope :upcoming, -> { where('start_time > ?', Time.current) }
  scope :today, -> { where(start_time: Date.current.beginning_of_day..Date.current.end_of_day) }
  scope :recent, -> { order(created_at: :desc) }

  private

  def end_time_after_start_time
    return unless start_time && end_time

    errors.add(:end_time, 'must be after start time') if end_time < start_time
  end
end
