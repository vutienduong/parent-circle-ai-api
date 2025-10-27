class UserMailer < ApplicationMailer
  def welcome_email(user)
    @user = user
    @login_url = "#{Rails.application.config.frontend_url}/login"
    
    mail(
      to: @user.email,
      subject: 'Chào mừng bạn đến với ParentCircle!'
    )
  end

  def password_reset_instructions(user, token)
    @user = user
    @token = token
    @reset_url = "#{Rails.application.config.frontend_url}/reset-password?token=#{@token}"
    
    mail(
      to: @user.email,
      subject: 'Hướng dẫn đặt lại mật khẩu - ParentCircle'
    )
  end

  def community_invitation(user, community, inviter)
    @user = user
    @community = community
    @inviter = inviter
    @join_url = "#{Rails.application.config.frontend_url}/communities/#{@community.id}"
    
    mail(
      to: @user.email,
      subject: "#{@inviter.full_name} mời bạn tham gia #{@community.name}"
    )
  end

  def task_reminder(user, task)
    @user = user
    @task = task
    @task_url = "#{Rails.application.config.frontend_url}/tasks/#{@task.id}"
    
    mail(
      to: @user.email,
      subject: 'Nhắc nhở: Công việc sắp đến hạn'
    )
  end
end