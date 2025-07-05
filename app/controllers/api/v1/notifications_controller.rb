class Api::V1::NotificationsController < ApplicationController
  before_action :set_notification, only: [:show, :update, :destroy]

  def index
    @notifications = current_user.notifications.includes(:user)
    
    # Apply filters
    @notifications = @notifications.unread if params[:unread] == 'true'
    @notifications = @notifications.read if params[:read] == 'true'
    @notifications = @notifications.by_type(params[:type]) if params[:type].present?
    
    # Pagination
    page = params[:page]&.to_i || 1
    per_page = params[:per_page]&.to_i || 20
    per_page = 50 if per_page > 50
    
    @notifications = @notifications.recent.limit(per_page).offset((page - 1) * per_page)
    
    notifications_data = @notifications.map { |notification| notification_data(notification) }
    
    render_success({
      notifications: notifications_data,
      unread_count: current_user.notifications.unread.count,
      pagination: {
        current_page: page,
        per_page: per_page,
        total_count: current_user.notifications.count
      }
    }, 'Notifications retrieved successfully')
  end

  def show
    render_success(notification_data(@notification), 'Notification retrieved successfully')
  end

  def update
    if params[:mark_as_read] == 'true'
      @notification.mark_as_read!
      render_success(notification_data(@notification), 'Notification marked as read')
    elsif params[:mark_as_unread] == 'true'
      @notification.mark_as_unread!
      render_success(notification_data(@notification), 'Notification marked as unread')
    else
      render_error('Invalid action', :unprocessable_entity)
    end
  end

  def destroy
    @notification.destroy
    render_success(nil, 'Notification deleted successfully')
  end

  def mark_all_as_read
    current_user.notifications.unread.update_all(read_at: Time.current)
    render_success(nil, 'All notifications marked as read')
  end

  def unread_count
    count = current_user.notifications.unread.count
    render_success({ unread_count: count }, 'Unread count retrieved successfully')
  end

  private

  def set_notification
    @notification = current_user.notifications.find(params[:id])
  rescue ActiveRecord::RecordNotFound
    render_error('Notification not found', :not_found)
  end

  def notification_data(notification)
    {
      id: notification.id,
      title: notification.title,
      message: notification.message,
      notification_type: notification.notification_type,
      read: notification.read?,
      read_at: notification.read_at,
      data: notification.data,
      created_at: notification.created_at,
      time_ago: time_ago_in_words(notification.created_at)
    }
  end

  def time_ago_in_words(time)
    seconds_ago = (Time.current - time).to_i
    
    case seconds_ago
    when 0..59
      "#{seconds_ago} giây trước"
    when 60..3599
      "#{seconds_ago / 60} phút trước"
    when 3600..86399
      "#{seconds_ago / 3600} giờ trước"
    when 86400..2591999
      "#{seconds_ago / 86400} ngày trước"
    else
      time.strftime("%d/%m/%Y")
    end
  end
end