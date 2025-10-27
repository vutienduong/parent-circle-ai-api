class EngagementCalculationJob < ApplicationJob
  queue_as :low

  def perform
    User.find_each do |user|
      calculate_user_engagement(user)
    end
  end

  private

  def calculate_user_engagement(user)
    # Calculate engagement based on various activities
    score = 0
    
    # Posts engagement (10 points per post)
    score += user.posts.count * 10
    
    # Chat messages (5 points per message)
    score += user.chat_messages.where(role: 'user').count * 5
    
    # Completed tasks (3 points per completed task)
    score += user.tasks.where(completed: true).count * 3
    
    # Community memberships (15 points per community)
    score += user.communities.count * 15
    
    # Family events (8 points per event)
    score += user.family_events.count * 8
    
    # Marketplace items (5 points per item)
    score += user.marketplace_items.count * 5
    
    # Recent activity bonus (activities in last 7 days get 2x multiplier)
    recent_posts = user.posts.where('created_at > ?', 7.days.ago).count
    recent_tasks = user.tasks.where('updated_at > ? AND completed = ?', 7.days.ago, true).count
    
    recent_bonus = (recent_posts * 10 + recent_tasks * 3) * 1 # Additional multiplier
    score += recent_bonus
    
    # Update user's engagement score if we had a column for it
    # user.update_column(:engagement_score, score)
    
    Rails.logger.info "User #{user.id} engagement score: #{score}"
  end
end