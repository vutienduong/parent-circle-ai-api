class Post < ApplicationRecord
  belongs_to :user
  belongs_to :community

  # Validations
  validates :title, presence: true, length: { minimum: 5, maximum: 200 }
  validates :content, presence: true, length: { minimum: 10, maximum: 2000 }

  scope :recent, -> { order(created_at: :desc) }
  scope :by_community, ->(community_id) { where(community_id: community_id) }
end
