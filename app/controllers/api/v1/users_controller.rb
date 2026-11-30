# frozen_string_literal: true

# users_controller.rb
# Copyright (C) 2024 Daniel Tinivella <tinix@debian>
#
# Distributed under terms of the MIT license.
#
module Api
  module V1
    class UsersController < ApplicationController
      # POST api/v1/auth/register
      def create
        @user = User.new(user_params)
        @user.role = default_role

        if @user.save
          UserNotifierMailer.send_signup_email(@user).deliver_later
          render json: user_with_token(@user), status: :created
        else
          render json: { errors: @user.errors }, status: :unprocessable_entity
        end
      end

      private

      def user_params
        params.require(:user).permit(:email, :first_name, :last_name, :password, :image)
      end

      def default_role
        Role.create_with(description: 'application user').find_or_create_by!(name: 'user')
      end
    end
  end
end
