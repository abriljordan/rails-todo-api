require 'jwt'

# Use Rails credentials for production, fallback to a development key
JWT_SECRET = Rails.application.credentials.jwt_secret || Rails.application.credentials.secret_key_base

# Configure JWT options
JWT_OPTIONS = {
  algorithm: 'HS256',
  exp_leeway: 30, # 30 seconds leeway for clock skew
  verify_expiration: true
}.freeze 