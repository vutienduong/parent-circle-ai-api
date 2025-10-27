class Api::V1::AuthenticationController < ApplicationController
  skip_before_action :authenticate_request, only: [:login]

  def login
    user = User.find_by(email: params[:email])
    
    if user&.valid_password?(params[:password])
      token = JsonWebToken.encode(user_id: user.id)
      time = Time.current + Rails.application.config.jwt_expiration.seconds
      
      render json: {
        token: token,
        exp: time.strftime("%m-%d-%Y %H:%M"),
        user: user_data(user)
      }, status: :ok
    else
      render json: { error: Message.invalid_credentials }, status: :unauthorized
    end
  end

  def logout
    # With JWT, logout is handled client-side by removing the token
    # Optionally, you can implement token blacklisting here
    render json: { message: 'Logged out successfully' }, status: :ok
  end

  private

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