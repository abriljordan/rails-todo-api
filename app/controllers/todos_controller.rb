class TodosController < ApplicationController
  before_action :require_authentication
  before_action :set_todo, only: [:show, :update, :destroy]

  def index
    @todos = Current.user.todos
      .order(created_at: :desc)
      .page(params[:page] || 1)
      .per(params[:limit] || 10)
    
    render json: {
      data: @todos.map { |todo| todo_response(todo) },
      page: @todos.current_page,
      limit: @todos.limit_value,
      total: @todos.total_count
    }
  end

  def show
    render json: todo_response(@todo)
  end

  def create
    @todo = Current.user.todos.build(todo_params)
    
    if @todo.save
      render json: todo_response(@todo), status: :created
    else
      render json: { errors: @todo.errors.full_messages }, status: :unprocessable_entity
    end
  end

  def update
    if @todo.update(todo_params)
      render json: todo_response(@todo)
    else
      render json: { errors: @todo.errors.full_messages }, status: :unprocessable_entity
    end
  end

  def destroy
    @todo.destroy
    head :no_content
  end

  private

  def set_todo
    @todo = Current.user.todos.find(params[:id])
  rescue ActiveRecord::RecordNotFound
    render json: { error: 'Todo not found' }, status: :not_found
  end

  def todo_params
    params.require(:todo).permit(:title, :description, :completed)
  end

  def todo_response(todo)
    {
      id: todo.id,
      title: todo.title,
      description: todo.description,
      completed: todo.completed
    }
  end
end
