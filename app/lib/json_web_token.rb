class JsonWebToken
  SECRET_KEY = Rails.application.config.jwt_secret

  def self.encode(payload, exp = Rails.application.config.jwt_expiration)
    payload[:exp] = exp.from_now.to_i
    JWT.encode(payload, SECRET_KEY)
  end

  def self.decode(token)
    body = JWT.decode(token, SECRET_KEY)[0]
    HashWithIndifferentAccess.new body
  rescue JWT::ExpiredSignature => e
    raise ExceptionHandler::ExpiredSignature, e.message
  rescue JWT::DecodeError => e
    raise ExceptionHandler::InvalidToken, e.message
  end
end