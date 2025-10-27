class Api::V1::ProfileController < ApplicationController
  def show
    render json: {
      user: user_data(current_user)
    }, status: :ok
  end

  def update
    if current_user.update(profile_params)
      render json: {
        message: 'Profile updated successfully',
        user: user_data(current_user)
      }, status: :ok
    else
      render json: {
        message: 'Profile update failed',
        errors: current_user.errors.full_messages
      }, status: :unprocessable_entity
    end
  end

  def delete_account
    if current_user.valid_password?(params[:password])
      current_user.destroy
      render json: { message: 'Account deleted successfully' }, status: :ok
    else
      render json: { error: 'Password is incorrect' }, status: :unauthorized
    end
  end

  private

  def profile_params
    params.require(:user).permit(
      :first_name, :last_name, :location, :email,
      children_ages: [], parenting_goals: [], preferences: {}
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
      preferences: user.preferences,
      created_at: user.created_at,
      updated_at: user.updated_at
    }
  end
end