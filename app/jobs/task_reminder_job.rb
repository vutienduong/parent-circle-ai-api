class TaskReminderJob < ApplicationJob
  queue_as :default

  def perform
    # Find tasks that are due tomorrow and not completed
    tomorrow = Date.tomorrow
    tasks_due_tomorrow = Task.where(due_date: tomorrow, completed: false)
    
    tasks_due_tomorrow.find_each do |task|
      UserMailer.task_reminder(task.user, task).deliver_now
    end
  end
end