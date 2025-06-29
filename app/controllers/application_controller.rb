class ApplicationController < ActionController::API
  # Skip authentication for demo purposes - enable when authentication is implemented
  # before_action :authenticate_user!
  before_action :configure_permitted_parameters, if: :devise_controller?

  # Mock current_user for demo
  def current_user
    @current_user ||= User.first || User.create!(
      email: 'demo@parentcircle.vn',
      password: 'password123',
      first_name: 'Demo',
      last_name: 'User',
      location: 'Hà Nội',
      children_ages: [2, 5],
      parenting_goals: ['sleep_training', 'education'],
      preferences: { language: 'vi', notifications: true }
    )
  end

  private

  def configure_permitted_parameters
    devise_parameter_sanitizer.permit(:sign_up, keys: [:first_name, :last_name, :location, :children_ages, :parenting_goals, :preferences])
    devise_parameter_sanitizer.permit(:account_update, keys: [:first_name, :last_name, :location, :children_ages, :parenting_goals, :preferences])
  end

  def render_error(message, status = :unprocessable_entity)
    render json: { error: message }, status: status
  end

  def render_success(data, message = 'Success')
    render json: { data: data, message: message }, status: :ok
  end
end
