class Api::V1::DashboardController < ApplicationController
  before_action :authenticate_user!, except: [:stats]
  skip_before_action :authenticate_request, only: [:stats]

  def engagement
    stats = {
      total_communities: Community.count,
      total_posts: Post.count,
      total_users: User.count,
      user_engagement: current_user.engagement_score,
      recent_activities: get_recent_activities,
      upcoming_events: get_upcoming_events,
      pending_tasks: get_pending_tasks
    }
    
    render_success(stats, 'Engagement data retrieved successfully')
  end

  def stats
    # Overall platform statistics for homepage/communities page
    render json: {
      data: {
        total_members: User.count,
        total_communities: Community.count,
        total_posts: Post.count,
        total_marketplace_items: MarketplaceItem.count,
        total_events: FamilyEvent.count,
        total_tasks: Task.count,
        active_users_this_month: User.joins(:posts).where(posts: { created_at: 1.month.ago..Time.current }).distinct.count,
        new_communities_this_month: Community.where(created_at: 1.month.ago..Time.current).count
      }
    }
  end

  private

  def get_recent_activities
    activities = []
    
    # Recent posts
    recent_posts = current_user.posts.includes(:community).recent.limit(5)
    recent_posts.each do |post|
      activities << {
        type: 'post',
        title: post.title,
        community: post.community.name,
        created_at: post.created_at
      }
    end
    
    # Recent community joins
    recent_memberships = current_user.community_memberships.includes(:community).recent.limit(3)
    recent_memberships.each do |membership|
      activities << {
        type: 'community_join',
        title: "Joined #{membership.community.name}",
        community: membership.community.name,
        created_at: membership.joined_at
      }
    end
    
    activities.sort_by { |a| a[:created_at] }.reverse.first(10)
  end

  def get_upcoming_events
    current_user.family_events.upcoming.limit(5).map do |event|
      {
        id: event.id,
        title: event.title,
        start_time: event.start_time,
        end_time: event.end_time,
        description: event.description
      }
    end
  end

  def get_pending_tasks
    current_user.tasks.pending.priority_order.limit(5).map do |task|
      {
        id: task.id,
        title: task.title,
        due_date: task.due_date,
        priority: task.priority,
        is_overdue: task.due_date && task.due_date.to_date < Date.current && !task.completed,
        is_due_soon: task.due_date && task.due_date.to_date <= 3.days.from_now.to_date && !task.completed,
        days_until_due: task.due_date ? (task.due_date.to_date - Date.current).to_i : nil,
      }
    end
  end
end
