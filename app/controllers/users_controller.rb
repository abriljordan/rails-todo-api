class UsersController < ApplicationController
  skip_before_action :require_authentication, only: :create

  def create
    @user = User.new(user_params)
    
    if @user.save
      token = generate_token_for(@user)
      render json: { token: token }, status: :created
    else
      render json: { errors: @user.errors.full_messages }, status: :unprocessable_entity
    end
  end

  private

  def user_params
    params.require(:user).permit(:email_address, :password, :password_confirmation)
  end
end 