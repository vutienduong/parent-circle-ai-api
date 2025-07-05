Rails.application.configure do
  config.frontend_url = ENV['FRONTEND_URL'] || 'http://localhost:3001'
  config.app_name = 'ParentCircle'
  config.support_email = 'support@parentcircle.vn'
end