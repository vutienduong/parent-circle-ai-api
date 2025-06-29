class Api::V1::MarketplaceItemsController < ApplicationController
  before_action :set_marketplace_item, only: [:show, :update, :destroy]

  def index
    @items = MarketplaceItem.includes(:user)
                           .where(available: true)
                           .order(created_at: :desc)
    
    # Apply filters
    @items = @items.where(category: params[:category]) if params[:category].present?
    @items = @items.where(condition: params[:condition]) if params[:condition].present?
    @items = @items.where('price <= ?', params[:max_price]) if params[:max_price].present?
    @items = @items.where('price >= ?', params[:min_price]) if params[:min_price].present?
    
    # Search
    if params[:search].present?
      @items = @items.where('title ILIKE ? OR description ILIKE ?', 
                           "%#{params[:search]}%", "%#{params[:search]}%")
    end
    
    # Location-based search (basic implementation)
    if params[:location].present?
      @items = @items.joins(:user).where('users.location ILIKE ?', "%#{params[:location]}%")
    end

    items_data = @items.limit(20).map do |item|
      {
        id: item.id,
        title: item.title,
        description: item.description,
        price: item.price,
        category: item.category,
        condition: item.condition,
        location: item.user.location,
        seller: {
          id: item.user.id,
          name: item.user.full_name,
          location: item.user.location
        },
        created_at: item.created_at,
        images: item.images || []
      }
    end

    render_success(items_data, 'Marketplace items retrieved successfully')
  end

  def show
    item_data = {
      id: @item.id,
      title: @item.title,
      description: @item.description,
      price: @item.price,
      category: @item.category,
      condition: @item.condition,
      available: @item.available,
      seller: {
        id: @item.user.id,
        name: @item.user.full_name,
        location: @item.user.location,
        phone: @item.user.phone,
        email: @item.user.email
      },
      created_at: @item.created_at,
      updated_at: @item.updated_at,
      images: @item.images || []
    }

    render_success(item_data, 'Marketplace item retrieved successfully')
  end

  def create
    @item = current_user.marketplace_items.build(marketplace_item_params)
    
    if @item.save
      render_success(marketplace_item_json(@item), 'Item created successfully', :created)
    else
      render_error(@item.errors.full_messages, :unprocessable_entity)
    end
  end

  def update
    if @item.user == current_user && @item.update(marketplace_item_params)
      render_success(marketplace_item_json(@item), 'Item updated successfully')
    else
      render_error('Unauthorized or validation failed', :forbidden)
    end
  end

  def destroy
    if @item.user == current_user
      @item.update(available: false)
      render_success(nil, 'Item marked as unavailable')
    else
      render_error('Unauthorized', :forbidden)
    end
  end

  private

  def set_marketplace_item
    @item = MarketplaceItem.find(params[:id])
  rescue ActiveRecord::RecordNotFound
    render_error('Item not found', :not_found)
  end

  def marketplace_item_params
    params.require(:marketplace_item).permit(:title, :description, :price, :category, :condition, :available, images: [])
  end

  def marketplace_item_json(item)
    {
      id: item.id,
      title: item.title,
      description: item.description,
      price: item.price,
      category: item.category,
      condition: item.condition,
      available: item.available,
      seller: {
        id: item.user.id,
        name: item.user.full_name,
        location: item.user.location
      },
      created_at: item.created_at,
      images: item.images || []
    }
  end
end
