class CustomFailureApp < Devise::FailureApp
  def respond
    json_error_response
  end

  private

  def json_error_response
    self.status = 401
    self.content_type = 'application/json'
    self.response_body = {
      error: 'Unauthorized',
      message: 'Invalid or missing authentication token'
    }.to_json
  end
end 