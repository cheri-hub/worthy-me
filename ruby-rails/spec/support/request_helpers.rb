# frozen_string_literal: true

module RequestHelpers
  def auth_headers(user)
    post '/api/v1/users/sign_in',
         params: { user: { email: user.email, password: 'password123' } },
         as: :json

    jwt = response.headers['Authorization']
    { 'Authorization' => jwt }
  end
end

RSpec.configure do |config|
  config.include RequestHelpers, type: :request
end
