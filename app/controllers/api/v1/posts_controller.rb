class Api::V1::PostsController < ApplicationController
  before_action :set_post, only: [:show, :update, :destroy]

  def index
    @posts = Post.includes(:user, :community)
    
    # Filter by community
    if params[:community_id].present?
      @posts = @posts.where(community_id: params[:community_id])
    end
    
    # Filter by current user's posts
    if params[:my_posts] == 'true'
      @posts = @posts.where(user_id: current_user.id)
    end
    
    # Filter by current user's communities
    if params[:my_communities] == 'true'
      community_ids = current_user.communities.pluck(:id)
      @posts = @posts.where(community_id: community_ids)
    end
    
    # Search functionality
    if params[:search].present?
      @posts = @posts.where('title ILIKE ? OR content ILIKE ?', 
                           "%#{params[:search]}%", "%#{params[:search]}%")
    end
    
    # Sort posts
    case params[:sort]
    when 'oldest'
      @posts = @posts.order(created_at: :asc)
    when 'title'
      @posts = @posts.order(:title)
    else
      @posts = @posts.recent
    end
    
    # Pagination
    page = params[:page]&.to_i || 1
    per_page = params[:per_page]&.to_i || 20
    per_page = 50 if per_page > 50 # Limit max per page
    
    @posts = @posts.limit(per_page).offset((page - 1) * per_page)
    
    posts_data = @posts.map { |post| post_data(post) }
    
    render_success({
      posts: posts_data,
      pagination: {
        current_page: page,
        per_page: per_page,
        total_count: @posts.count
      }
    }, 'Posts retrieved successfully')
  end

  def show
    render_success(post_data(@post), 'Post retrieved successfully')
  end

  def create
    @post = current_user.posts.build(post_params)
    
    if @post.save
      render_success(post_data(@post), 'Post created successfully', :created)
    else
      render_error(@post.errors.full_messages, :unprocessable_entity)
    end
  end

  def update
    if @post.user == current_user && @post.update(post_params)
      render_success(post_data(@post), 'Post updated successfully')
    else
      render_error('Unauthorized or validation failed', :forbidden)
    end
  end

  def destroy
    if @post.user == current_user
      @post.destroy
      render_success(nil, 'Post deleted successfully')
    else
      render_error('Unauthorized', :forbidden)
    end
  end

  # Additional actions
  def by_community
    community_id = params[:community_id]
    community = Community.find(community_id)
    
    @posts = community.posts.includes(:user, :community).recent
    
    # Apply search if provided
    if params[:search].present?
      @posts = @posts.where('title ILIKE ? OR content ILIKE ?', 
                           "%#{params[:search]}%", "%#{params[:search]}%")
    end
    
    # Pagination
    page = params[:page]&.to_i || 1
    per_page = params[:per_page]&.to_i || 20
    per_page = 50 if per_page > 50
    
    @posts = @posts.limit(per_page).offset((page - 1) * per_page)
    
    posts_data = @posts.map { |post| post_data(post) }
    
    render_success({
      posts: posts_data,
      community: {
        id: community.id,
        name: community.name,
        description: community.description
      },
      pagination: {
        current_page: page,
        per_page: per_page,
        total_count: community.posts.count
      }
    }, 'Community posts retrieved successfully')
  rescue ActiveRecord::RecordNotFound
    render_error('Community not found', :not_found)
  end

  def my_posts
    @posts = current_user.posts.includes(:community).recent
    
    # Apply search if provided
    if params[:search].present?
      @posts = @posts.where('title ILIKE ? OR content ILIKE ?', 
                           "%#{params[:search]}%", "%#{params[:search]}%")
    end
    
    # Pagination
    page = params[:page]&.to_i || 1
    per_page = params[:per_page]&.to_i || 20
    per_page = 50 if per_page > 50
    
    @posts = @posts.limit(per_page).offset((page - 1) * per_page)
    
    posts_data = @posts.map { |post| post_data(post) }
    
    render_success({
      posts: posts_data,
      pagination: {
        current_page: page,
        per_page: per_page,
        total_count: current_user.posts.count
      }
    }, 'My posts retrieved successfully')
  end

  private

  def set_post
    @post = Post.find(params[:id])
  rescue ActiveRecord::RecordNotFound
    render_error('Post not found', :not_found)
  end

  def post_params
    params.require(:post).permit(:title, :content, :community_id)
  end

  def post_data(post)
    {
      id: post.id,
      title: post.title,
      content: post.content,
      author: {
        id: post.user.id,
        name: post.user.full_name,
        location: post.user.location
      },
      community: {
        id: post.community.id,
        name: post.community.name,
        category: post.community.category
      },
      created_at: post.created_at,
      updated_at: post.updated_at,
      time_ago: time_ago_in_words(post.created_at),
      is_author: post.user == current_user
    }
  end

  def time_ago_in_words(time)
    seconds_ago = (Time.current - time).to_i
    
    case seconds_ago
    when 0..59
      "#{seconds_ago} giây trước"
    when 60..3599
      "#{seconds_ago / 60} phút trước"
    when 3600..86399
      "#{seconds_ago / 3600} giờ trước"
    when 86400..2591999
      "#{seconds_ago / 86400} ngày trước"
    else
      time.strftime("%d/%m/%Y")
    end
  end
end
