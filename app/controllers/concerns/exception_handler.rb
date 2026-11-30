# frozen_string_literal: true

#
# exception_handler.rb
# Copyright (C) 2024 Daniel Tinivella <tinix@debian>
#
# Distributed under terms of the MIT license.
#
module ExceptionHandler
  extend ActiveSupport::Concern

  class AuthenticationError < StandardError; end

  included do
    rescue_from ExceptionHandler::AuthenticationError, with: :handle_unauthenticated
    rescue_from ActiveRecord::RecordNotFound do |e|
      render json: { errors: e.message }, status: :not_found
    end
    rescue_from ActiveRecord::RecordInvalid, with: :handle_record_invalid
    rescue_from ActionController::ParameterMissing do |e|
      render json: { errors: e.message }, status: :bad_request
    end
  end

  private

  def handle_unauthenticated
    render json: { errors: 'Invalid email or password' }, status: :unauthorized
  end

  def handle_record_invalid(exception)
    render json: { errors: exception.record.errors }, status: :unprocessable_entity
  end
end
