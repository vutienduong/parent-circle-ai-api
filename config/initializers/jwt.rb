Rails.application.config.jwt_secret = ENV['JWT_SECRET'] || Rails.application.secrets.secret_key_base
Rails.application.config.jwt_expiration = 24.hours.to_i