class ApplicationController < ActionController::API
  include ActionController::Cookies
  
  before_action :authenticate_user!
  before_action :configure_permitted_parameters, if: :devise_controller?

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
