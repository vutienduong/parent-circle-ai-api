class Api::V1::DashboardController < ApplicationController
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
    stats = {
      communities_by_category: Community.group(:category).count,
      posts_by_day: Post.group_by_day(:created_at, last: 7).count,
      tasks_completion_rate: calculate_task_completion_rate,
      popular_communities: get_popular_communities
    }
    
    render_success(stats, 'Statistics retrieved successfully')
  end

  private

  def get_recent_activities
    activities = []
    
    # Recent posts
    current_user.posts.recent.limit(3).each do |post|
      activities << {
        type: 'post',
        title: "Đăng bài: #{post.title}",
        description: post.community.name,
        created_at: post.created_at
      }
    end
    
    # Recent completed tasks
    current_user.tasks.completed.limit(2).each do |task|
      activities << {
        type: 'task',
        title: "Hoàn thành: #{task.title}",
        description: 'Công việc gia đình',
        created_at: task.updated_at
      }
    end
    
    activities.sort_by { |a| a[:created_at] }.reverse.first(5)
  end

  def get_upcoming_events
    current_user.family_events.upcoming.limit(3).map do |event|
      {
        id: event.id,
        title: event.title,
        start_time: event.start_time,
        days_until: (event.start_time.to_date - Date.current).to_i
      }
    end
  end

  def get_pending_tasks
    current_user.tasks.pending.high_priority.limit(3).map do |task|
      {
        id: task.id,
        title: task.title,
        priority: task.priority,
        due_date: task.due_date,
        days_until: task.due_date ? (task.due_date.to_date - Date.current).to_i : nil
      }
    end
  end

  def calculate_task_completion_rate
    total_tasks = current_user.tasks.count
    completed_tasks = current_user.tasks.completed.count
    
    return 0 if total_tasks.zero?
    
    (completed_tasks.to_f / total_tasks * 100).round(1)
  end

  def get_popular_communities
    Community.joins(:community_memberships)
             .group('communities.id', 'communities.name')
             .order('COUNT(community_memberships.id) DESC')
             .limit(5)
             .pluck('communities.name', 'COUNT(community_memberships.id)')
             .map { |name, count| { name: name, members_count: count } }
  end
end
