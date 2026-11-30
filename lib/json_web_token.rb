# frozen_string_literal: true

#
# json_web_token.rb
# Copyright (C) 2024 Daniel Tinivella <tinix@debian>
#
# Distributed under terms of the MIT license.
#
class JsonWebToken
  ALGORITHM = 'HS256'

  class << self
    def encode(payload, exp = 24.hours.from_now)
      JWT.encode(payload.merge(exp: exp.to_i), secret, ALGORITHM)
    end

    def decode(token)
      decoded = JWT.decode(token, secret, true, algorithm: ALGORITHM).first
      ActiveSupport::HashWithIndifferentAccess.new(decoded)
    end

    private

    def secret
      ENV.fetch('JWT_SECRET') { Rails.application.secret_key_base }
    end
  end
end
