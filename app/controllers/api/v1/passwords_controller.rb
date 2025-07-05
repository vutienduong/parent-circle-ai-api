class Api::V1::PasswordsController < ApplicationController
  skip_before_action :authenticate_request

  def forgot
    user = User.find_by(email: params[:email])
    
    if user
      reset_token = user.send_reset_password_instructions
      # Also send our custom email
      UserMailer.password_reset_instructions(user, reset_token).deliver_later
      render json: { message: 'Password reset instructions sent to your email' }, status: :ok
    else
      render json: { error: 'Email not found' }, status: :not_found
    end
  end

  def reset
    user = User.reset_password_by_token(
      reset_password_token: params[:token],
      password: params[:password],
      password_confirmation: params[:password_confirmation]
    )

    if user.errors.empty?
      render json: { message: 'Password has been reset successfully' }, status: :ok
    else
      render json: { 
        message: 'Password reset failed',
        errors: user.errors.full_messages 
      }, status: :unprocessable_entity
    end
  end

  def change
    if current_user.valid_password?(params[:current_password])
      if current_user.update(password: params[:new_password], password_confirmation: params[:password_confirmation])
        render json: { message: 'Password changed successfully' }, status: :ok
      else
        render json: { 
          message: 'Password change failed',
          errors: current_user.errors.full_messages 
        }, status: :unprocessable_entity
      end
    else
      render json: { error: 'Current password is incorrect' }, status: :unauthorized
    end
  end
end