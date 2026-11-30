# frozen_string_literal: true

#
# authenticable.rb
# Copyright (C) 2024 Daniel Tinivella <tinix@debian>
#
# Distributed under terms of the MIT license.
#
module Authenticable
  extend ActiveSupport::Concern

  def current_user
    return @current_user if defined?(@current_user)

    @current_user = user_from_token
  end

  def authenticate_with_token!
    return if current_user.present?

    render json: { errors: 'Not authenticated' }, status: :unauthorized
  end

  private

  def user_with_token(user)
    { user: UserSerializer.new(user).serializable_hash,
      token: JsonWebToken.encode(user_id: user.id) }
  end

  def user_from_token
    token = request.headers['Authorization']&.split&.last
    return if token.blank?

    decoded = JsonWebToken.decode(token)
    User.kept.find_by(id: decoded[:user_id])
  rescue JWT::DecodeError
    nil
  end
end
