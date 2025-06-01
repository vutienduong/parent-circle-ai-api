class ChatMessage < ApplicationRecord
  belongs_to :user

  # Validations
  validates :content, presence: true, length: { minimum: 1, maximum: 2000 }
  validates :role, presence: true, inclusion: { in: %w[user assistant] }
  validates :session_id, presence: true

  scope :by_session, ->(session_id) { where(session_id: session_id) }
  scope :user_messages, -> { where(role: 'user') }
  scope :assistant_messages, -> { where(role: 'assistant') }
  scope :recent, -> { order(created_at: :desc) }
end
