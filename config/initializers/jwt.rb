# JWT Configuration
jwt_secret = ENV['JWT_SECRET'] || Rails.application.config.secret_key_base || Rails.application.secrets.secret_key_base || 'fallback-secret-key-for-development'

Rails.application.config.jwt_secret = jwt_secret
Rails.application.config.jwt_expiration = 24

# Ensure JWT secret is not nil
raise 'JWT secret key is not configured' if Rails.application.config.jwt_secret.nil?