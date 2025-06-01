class CommunityMembership < ApplicationRecord
  belongs_to :user
  belongs_to :community

  # Validations
  validates :user_id, uniqueness: { scope: :community_id, message: "is already a member of this community" }

  # Default values
  after_initialize :set_defaults

  scope :recent, -> { order(joined_at: :desc) }

  private

  def set_defaults
    self.joined_at ||= Time.current
  end
end
