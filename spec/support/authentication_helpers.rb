module AuthenticationHelpers
  # Signs in by posting real credentials, so the session cookie is set exactly
  # as it would be in the app.
  def sign_in_as(user, password: "password123")
    post session_path, params: { email_address: user.email_address, password: password }
    user
  end
end

RSpec.configure do |config|
  config.include AuthenticationHelpers, type: :request
end
