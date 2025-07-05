class NotificationService
  def self.create_task_reminder(user, task)
    user.notifications.create!(
      title: 'Nhắc nhở công việc',
      message: "Công việc '#{task.title}' sắp đến hạn vào #{task.due_date&.strftime('%d/%m/%Y')}",
      notification_type: 'task_reminder',
      data: {
        task_id: task.id,
        task_title: task.title,
        due_date: task.due_date
      }
    )
  end

  def self.create_community_invitation(user, community, inviter)
    user.notifications.create!(
      title: 'Lời mời tham gia cộng đồng',
      message: "#{inviter.full_name} mời bạn tham gia cộng đồng '#{community.name}'",
      notification_type: 'community_invitation',
      data: {
        community_id: community.id,
        community_name: community.name,
        inviter_id: inviter.id,
        inviter_name: inviter.full_name
      }
    )
  end

  def self.create_new_post_notification(users, post)
    users.find_each do |user|
      next if user == post.user # Don't notify the author
      
      user.notifications.create!(
        title: 'Bài viết mới trong cộng đồng',
        message: "Có bài viết mới '#{post.title}' trong cộng đồng #{post.community.name}",
        notification_type: 'new_post',
        data: {
          post_id: post.id,
          post_title: post.title,
          community_id: post.community.id,
          community_name: post.community.name,
          author_name: post.user.full_name
        }
      )
    end
  end

  def self.create_task_overdue(user, task)
    user.notifications.create!(
      title: 'Công việc quá hạn',
      message: "Công việc '#{task.title}' đã quá hạn từ #{task.due_date&.strftime('%d/%m/%Y')}",
      notification_type: 'task_due',
      data: {
        task_id: task.id,
        task_title: task.title,
        due_date: task.due_date,
        days_overdue: (Date.current - task.due_date.to_date).to_i
      }
    )
  end

  def self.create_event_reminder(user, event)
    user.notifications.create!(
      title: 'Nhắc nhở sự kiện',
      message: "Sự kiện '#{event.title}' sẽ diễn ra vào #{event.start_time.strftime('%d/%m/%Y %H:%M')}",
      notification_type: 'event_reminder',
      data: {
        event_id: event.id,
        event_title: event.title,
        start_time: event.start_time
      }
    )
  end

  def self.create_general(user, title, message, data = {})
    user.notifications.create!(
      title: title,
      message: message,
      notification_type: 'general',
      data: data
    )
  end
end