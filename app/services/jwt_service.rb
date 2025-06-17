class JwtService
  HMAC_SECRET = Rails.application.credentials.secret_key_base
  ALGORITHM = 'HS256'.freeze

  class << self
    def encode(payload)
      payload = payload.dup
      payload[:exp] = 24.hours.from_now.to_i
      payload[:iat] = Time.current.to_i
      payload[:jti] = SecureRandom.uuid # Unique token ID for tracking/revocation

      JWT.encode(payload, HMAC_SECRET, ALGORITHM)
    end

    def decode(token)
      decoded = JWT.decode(
        token,
        HMAC_SECRET,
        true,
        {
          algorithm: ALGORITHM,
          exp_leeway: 5.minutes,
          verify_expiration: true
        }
      ).first

      HashWithIndifferentAccess.new(decoded)
    rescue JWT::ExpiredSignature
      raise JWT::ExpiredSignature, "Token has expired"
    rescue JWT::DecodeError => e
      raise JWT::DecodeError, "Invalid token: #{e.message}"
    end

    def blacklist_token(token)
      # In a real application, you might want to store this in Redis
      # For now, we'll just raise an error if the token is expired
      decode(token)
    rescue JWT::ExpiredSignature
      true # Token is already expired, consider it blacklisted
    rescue JWT::DecodeError
      false # Invalid token, not blacklisted
    end
  end
end 