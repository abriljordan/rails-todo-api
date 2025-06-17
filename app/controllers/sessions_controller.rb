class SessionsController < ApplicationController
  skip_before_action :require_authentication, only: :create

  def create
    if user = User.authenticate_by(params.permit(:email_address, :password))
      token = generate_token_for(user)
      render json: { token: token }
    else
      render json: { error: "Invalid email or password" }, status: :unauthorized
    end
  end

  def destroy
    # Since we're using JWT, we don't need to destroy anything server-side
    # The client should just remove the token
    head :no_content
  end
end
