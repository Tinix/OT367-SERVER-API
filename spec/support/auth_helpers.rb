# frozen_string_literal: true

module AuthHelpers
  def auth_headers_for(user)
    { 'Authorization' => "Bearer #{JsonWebToken.encode(user_id: user.id)}" }
  end
end

RSpec.configure do |config|
  config.include AuthHelpers, type: :request
end
