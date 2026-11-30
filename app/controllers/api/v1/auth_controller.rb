# frozen_string_literal: true

#
# auth_controller.rb
# Copyright (C) 2024 Daniel Tinivella <tinix@debian>
#
# Distributed under terms of the MIT license.
#
module Api
  module V1
    class AuthController < ApplicationController
      # POST api/v1/auth/login
      def create
        user = User.kept.find_by(email: login_params[:email].to_s.downcase)
        unless user&.authenticate(login_params[:password])
          raise ExceptionHandler::AuthenticationError
        end

        render json: user_with_token(user), status: :ok
      end

      private

      def login_params
        params.require(:user).permit(:email, :password)
      end
    end
  end
end
