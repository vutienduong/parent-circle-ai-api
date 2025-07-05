class User < ApplicationRecord
  # Include default devise modules. Others available are:
  # :confirmable, :lockable, :timeoutable, :trackable and :omniauthable
  devise :database_authenticatable, :registerable,
         :recoverable, :rememberable, :validatable

  # Associations
  has_many :posts, dependent: :destroy
  has_many :family_events, dependent: :destroy
  has_many :tasks, dependent: :destroy
  has_many :chat_messages, dependent: :destroy
  has_many :marketplace_items, dependent: :destroy
  has_many :community_memberships, dependent: :destroy
  has_many :communities, through: :community_memberships
  has_many :notifications, dependent: :destroy

  # Validations
  validates :first_name, presence: true, length: { minimum: 2, maximum: 50 }
  validates :last_name, presence: true, length: { minimum: 2, maximum: 50 }
  validates :location, presence: true

  # Serialize JSON fields
  serialize :children_ages, coder: JSON
  serialize :parenting_goals, coder: JSON
  serialize :preferences, coder: JSON

  def full_name
    "#{first_name} #{last_name}"
  end

  def engagement_score
    posts.count * 10 + chat_messages.where(role: 'user').count * 5 + tasks.where(completed: true).count * 3
  end
end
