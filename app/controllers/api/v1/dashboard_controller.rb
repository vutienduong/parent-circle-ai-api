class Api::V1::DashboardController < ApplicationController
  before_action :authenticate_user!

  def index
    render json: {
      platform_stats: platform_statistics,
      user_stats: user_statistics,
      recent_activities: recent_activities,
      upcoming_events: upcoming_events,
      pending_tasks: pending_tasks
    }
  end

  private

  def authenticate_user!
    begin
      token = request.headers['Authorization']&.split(' ')&.last
      return render json: { error: 'Missing token' }, status: :unauthorized unless token
      
      decoded = JsonWebToken.decode(token)
      @current_user = User.find(decoded[:user_id])
    rescue JWT::ExpiredSignature
      render json: { error: 'Token expired' }, status: :unauthorized
    rescue JWT::DecodeError, ActiveRecord::RecordNotFound
      render json: { error: 'Invalid token' }, status: :unauthorized
    end
  end

  def platform_statistics
    {
      total_communities: Community.count,
      total_posts: Post.count,
      total_users: User.count,
      total_events: FamilyEvent.count,
      total_tasks: Task.count,
      total_marketplace_items: MarketplaceItem.count
    }
  end

  def user_statistics
    {
      user_posts: @current_user.posts.count,
      user_events: @current_user.family_events.count,
      user_tasks: @current_user.tasks.count,
      user_communities: @current_user.communities.count,
      user_marketplace_items: @current_user.marketplace_items.count
    }
  end

  def recent_activities
    posts = @current_user.posts.recent.limit(3)
    events = @current_user.family_events.recent.limit(3)
    
    activities = []
    posts.each do |post|
      activities << {
        type: 'post',
        title: post.title,
        created_at: post.created_at,
        community: post.community.name
      }
    end
    
    events.each do |event|
      activities << {
        type: 'event',
        title: event.title,
        created_at: event.created_at,
        start_time: event.start_time
      }
    end
    
    activities.sort_by { |a| a[:created_at] }.reverse.first(5)
  end

  def upcoming_events
    @current_user.family_events
                 .where('start_time > ?', Time.current)
                 .order(:start_time)
                 .limit(5)
                 .select(:id, :title, :start_time, :end_time)
  end

  def pending_tasks
    @current_user.tasks
                 .where(completed: false)
                 .order(:due_date)
                 .limit(5)
                 .select(:id, :title, :due_date, :priority)
  end
end
