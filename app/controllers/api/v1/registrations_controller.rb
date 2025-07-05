class Api::V1::RegistrationsController < ApplicationController
  skip_before_action :authenticate_request, only: [:create]

  def create
    user = User.new(user_params)
    
    if user.save
      # Send welcome email
      UserMailer.welcome_email(user).deliver_later
      
      token = JsonWebToken.encode(user_id: user.id)
      time = Time.current + Rails.application.config.jwt_expiration.seconds
      
      render json: {
        message: Message.account_created,
        token: token,
        exp: time.strftime("%m-%d-%Y %H:%M"),
        user: user_data(user)
      }, status: :created
    else
      render json: {
        message: Message.account_not_created,
        errors: user.errors.full_messages
      }, status: :unprocessable_entity
    end
  end

  private

  def user_params
    params.require(:user).permit(
      :email, :password, :password_confirmation, :first_name, :last_name, 
      :location, children_ages: [], parenting_goals: [], preferences: {}
    )
  end

  def user_data(user)
    {
      id: user.id,
      email: user.email,
      first_name: user.first_name,
      last_name: user.last_name,
      full_name: user.full_name,
      location: user.location,
      children_ages: user.children_ages,
      parenting_goals: user.parenting_goals,
      preferences: user.preferences
    }
  end
end