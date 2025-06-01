class Api::V1::UsersController < ApplicationController
  before_action :set_user, only: [:show, :update]

  def index
    @users = User.all.limit(50)
    render_success(@users.map { |user| user_json(user) })
  end

  def show
    render_success(user_json(@user))
  end

  def update
    if @user.update(user_params)
      render_success(user_json(@user), 'Profile updated successfully')
    else
      render_error(@user.errors.full_messages.join(', '))
    end
  end

  private

  def set_user
    @user = params[:id] == 'me' ? current_user : User.find(params[:id])
  end

  def user_params
    params.require(:user).permit(:first_name, :last_name, :location, children_ages: [], parenting_goals: [], preferences: {})
  end

  def user_json(user)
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
      engagement_score: user.engagement_score,
      created_at: user.created_at
    }
  end
end
