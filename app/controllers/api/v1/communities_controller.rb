class Api::V1::CommunitiesController < ApplicationController
  before_action :set_community, only: [:show, :join, :leave, :update, :destroy, :members]

  def index
    @communities = Community.left_joins(:community_memberships)
                            .select('communities.*, COUNT(community_memberships.id) as members_count')
                            .group('communities.id')
    
    @communities = @communities.by_location(params[:location]) if params[:location].present?
    @communities = @communities.by_category(params[:category]) if params[:category].present?
    
    render_success(@communities.map { |community| community_json(community, preloaded_count: true) })
  end

  def show
    render_success(community_json(@community, include_posts: true))
  end

  def create
    @community = Community.new(community_params)
    
    if @community.save
      # Auto-join the creator to the community
      @community.community_memberships.create(user: current_user)
      render_success(community_json(@community), 'Community created successfully')
    else
      render_error(@community.errors.full_messages.join(', '))
    end
  end

  def join
    membership = @community.community_memberships.find_by(user: current_user)
    
    if membership
      render_error('You are already a member of this community')
    else
      @community.community_memberships.create(user: current_user, joined_at: Time.current)
      render_success(community_json(@community), 'Successfully joined the community')
    end
  end

  def leave
    membership = @community.community_memberships.find_by(user: current_user)
    
    if membership
      membership.destroy
      render_success(community_json(@community), 'Successfully left the community')
    else
      render_error('You are not a member of this community')
    end
  end

  def update
    if @community.update(community_params)
      render_success(community_json(@community), 'Community updated successfully')
    else
      render_error(@community.errors.full_messages.join(', '))
    end
  end

  def destroy
    @community.destroy
    render_success(nil, 'Community deleted successfully')
  end

  def members
    @members = @community.users.includes(:community_memberships)
    members_data = @members.map do |user|
      membership = user.community_memberships.find_by(community: @community)
      {
        id: user.id,
        name: user.full_name,
        location: user.location,
        joined_at: membership&.joined_at,
        engagement_score: user.engagement_score
      }
    end
    
    render_success(members_data, 'Community members retrieved successfully')
  end

  private

  def set_community
    @community = Community.find(params[:id])
  end

  def community_params
    params.require(:community).permit(:name, :description, :location, :category)
  end

  def community_json(community, include_posts: false, preloaded_count: false)
    result = {
      id: community.id,
      name: community.name,
      description: community.description,
      location: community.location,
      category: community.category,
      members_count: preloaded_count ? community.members_count : community.users.count,
      created_at: community.created_at
    }
    
    if include_posts
      result[:recent_posts] = community.posts.includes(:user).recent.limit(10).map do |post|
        {
          id: post.id,
          title: post.title,
          content: post.content[0..200] + (post.content.length > 200 ? '...' : ''),
          author: post.user.full_name,
          created_at: post.created_at
        }
      end
    end
    
    result
  end
end 