module Authentication
  extend ActiveSupport::Concern

  included do
    before_action :require_authentication
    rescue_from JWT::ExpiredSignature, with: :handle_expired_token
    rescue_from JWT::DecodeError, with: :handle_invalid_token
  end

  def authenticate
    if token = extract_token_from_header
      begin
        if payload = JwtService.decode(token)
          if JwtService.blacklist_token(token)
            Current.user = User.find_by(id: payload["user_id"])
          else
            render_unauthorized("Token has been invalidated")
          end
        end
      rescue JWT::ExpiredSignature
        render_unauthorized("Token has expired")
      rescue JWT::DecodeError
        render_unauthorized("Invalid token")
      end
    end
  end

  def require_authentication
    authenticate || render_unauthorized("Authentication required")
  end

  def render_unauthorized(message = "Unauthorized")
    render json: { error: message }, status: :unauthorized
  end

  private

  def extract_token_from_header
    request.headers["Authorization"]&.split(" ")&.last
  end

  def generate_token_for(user)
    payload = {
      user_id: user.id,
      email: user.email_address
    }
    JwtService.encode(payload)
  end

  def handle_expired_token
    render_unauthorized("Token has expired")
  end

  def handle_invalid_token
    render_unauthorized("Invalid token")
  end
end
