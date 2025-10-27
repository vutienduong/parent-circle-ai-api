class Api::V1::FamilyEventsController < ApplicationController
  before_action :set_family_event, only: [:show, :update, :destroy]

  def index
    @events = current_user.family_events.includes(:user)
    
    # Apply filters
    @events = @events.upcoming if params[:upcoming] == 'true'
    @events = @events.today if params[:today] == 'true'
    
    # Date range filter
    if params[:start_date].present?
      @events = @events.where('start_time >= ?', Date.parse(params[:start_date]))
    end
    
    if params[:end_date].present?
      @events = @events.where('start_time <= ?', Date.parse(params[:end_date]))
    end
    
    # Search by title
    if params[:search].present?
      @events = @events.where('title ILIKE ?', "%#{params[:search]}%")
    end
    
    # Sort by start time
    @events = @events.order(:start_time)
    
    events_data = @events.map { |event| event_data(event) }
    
    render_success(events_data, 'Family events retrieved successfully')
  end

  def show
    render_success(event_data(@event), 'Family event retrieved successfully')
  end

  def create
    @event = current_user.family_events.build(family_event_params)
    
    if @event.save
      render_success(event_data(@event), 'Family event created successfully', :created)
    else
      render_error(@event.errors.full_messages, :unprocessable_entity)
    end
  end

  def update
    if @event.update(family_event_params)
      render_success(event_data(@event), 'Family event updated successfully')
    else
      render_error(@event.errors.full_messages, :unprocessable_entity)
    end
  end

  def destroy
    @event.destroy
    render_success(nil, 'Family event deleted successfully')
  end

  private

  def set_family_event
    @event = current_user.family_events.find(params[:id])
  rescue ActiveRecord::RecordNotFound
    render_error('Family event not found', :not_found)
  end

  def family_event_params
    params.require(:family_event).permit(:title, :description, :start_time, :end_time)
  end

  def event_data(event)
    {
      id: event.id,
      title: event.title,
      description: event.description,
      start_time: event.start_time,
      end_time: event.end_time,
      duration: calculate_duration(event.start_time, event.end_time),
      is_upcoming: event.start_time > Time.current,
      is_today: event.start_time.to_date == Date.current,
      created_at: event.created_at,
      updated_at: event.updated_at
    }
  end

  def calculate_duration(start_time, end_time)
    return nil unless start_time && end_time
    
    duration_seconds = (end_time - start_time).to_i
    hours = duration_seconds / 3600
    minutes = (duration_seconds % 3600) / 60
    
    if hours > 0
      "#{hours}h #{minutes}m"
    else
      "#{minutes}m"
    end
  end
end
