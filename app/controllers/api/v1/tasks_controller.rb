class Api::V1::TasksController < ApplicationController
  before_action :set_task, only: [:show, :update, :destroy]

  def index
    @tasks = current_user.tasks.includes(:user)
    
    # Apply filters
    @tasks = @tasks.pending if params[:status] == 'pending'
    @tasks = @tasks.completed if params[:status] == 'completed'
    @tasks = @tasks.high_priority if params[:priority] == 'high'
    @tasks = @tasks.due_soon if params[:due_soon] == 'true'
    
    # Filter by priority
    if params[:priority_level].present?
      @tasks = @tasks.where(priority: params[:priority_level])
    end
    
    # Search by title
    if params[:search].present?
      @tasks = @tasks.where('title ILIKE ? OR description ILIKE ?', 
                           "%#{params[:search]}%", "%#{params[:search]}%")
    end
    
    # Filter by due date
    if params[:due_date].present?
      date = Date.parse(params[:due_date])
      @tasks = @tasks.where(due_date: date.beginning_of_day..date.end_of_day)
    end
    
    # Sort tasks
    case params[:sort]
    when 'priority'
      @tasks = @tasks.order(priority: :desc, created_at: :desc)
    when 'due_date'
      @tasks = @tasks.order(:due_date)
    when 'created_at'
      @tasks = @tasks.order(created_at: :desc)
    else
      @tasks = @tasks.order(completed: :asc, priority: :desc, created_at: :desc)
    end
    
    tasks_data = @tasks.map { |task| task_data(task) }
    
    render_success(tasks_data, 'Tasks retrieved successfully')
  end

  def show
    render_success(task_data(@task), 'Task retrieved successfully')
  end

  def create
    @task = current_user.tasks.build(task_params)
    
    if @task.save
      render_success(task_data(@task), 'Task created successfully', :created)
    else
      render_error(@task.errors.full_messages, :unprocessable_entity)
    end
  end

  def update
    if @task.update(task_params)
      render_success(task_data(@task), 'Task updated successfully')
    else
      render_error(@task.errors.full_messages, :unprocessable_entity)
    end
  end

  def destroy
    @task.destroy
    render_success(nil, 'Task deleted successfully')
  end

  # Additional actions
  def toggle_completed
    @task = current_user.tasks.find(params[:id])
    @task.update(completed: !@task.completed)
    
    status = @task.completed? ? 'completed' : 'pending'
    render_success(task_data(@task), "Task marked as #{status}")
  rescue ActiveRecord::RecordNotFound
    render_error('Task not found', :not_found)
  end

  def bulk_update
    task_ids = params[:task_ids]
    action = params[:action]
    
    tasks = current_user.tasks.where(id: task_ids)
    
    case action
    when 'complete'
      tasks.update_all(completed: true)
      render_success(nil, 'Tasks marked as completed')
    when 'incomplete'
      tasks.update_all(completed: false)
      render_success(nil, 'Tasks marked as incomplete')
    when 'delete'
      tasks.destroy_all
      render_success(nil, 'Tasks deleted successfully')
    else
      render_error('Invalid action', :unprocessable_entity)
    end
  end

  private

  def set_task
    @task = current_user.tasks.find(params[:id])
  rescue ActiveRecord::RecordNotFound
    render_error('Task not found', :not_found)
  end

  def task_params
    params.require(:task).permit(:title, :description, :completed, :priority, :due_date)
  end

  def task_data(task)
    {
      id: task.id,
      title: task.title,
      description: task.description,
      completed: task.completed,
      priority: task.priority,
      priority_label: priority_label(task.priority),
      due_date: task.due_date,
      is_overdue: task.due_date && task.due_date.to_date < Date.current && !task.completed,
      is_due_soon: task.due_date && task.due_date.to_date <= 3.days.from_now.to_date && !task.completed,
      days_until_due: task.due_date ? (task.due_date.to_date - Date.current).to_i : nil,
      created_at: task.created_at,
      updated_at: task.updated_at
    }
  end

  def priority_label(priority)
    case priority
    when 1
      'Very Low'
    when 2
      'Low'
    when 3
      'Medium'
    when 4
      'High'
    when 5
      'Very High'
    else
      'Unknown'
    end
  end
end
