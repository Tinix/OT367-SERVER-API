# frozen_string_literal: true

#
# roles_controller.rb
# Copyright (C) 2023 Daniel Tinivella <tinix@debian>
#
# Distributed under terms of the MIT license.
#
module Api
  module V1
    class RolesController < ApplicationController
      before_action :authenticate_with_token!
      before_action :authorize_admin!
      before_action :set_role, only: %i[show update destroy]

      # GET api/v1/roles
      def index
        render json: RoleSerializer.new(Role.kept).serializable_hash
      end

      # GET api/v1/roles/1
      def show
        render json: serialize_role
      end

      # POST api/v1/roles
      def create
        @role = Role.new(role_params)

        if @role.save
          render json: serialize_role, status: :created
        else
          render json: { errors: @role.errors }, status: :unprocessable_entity
        end
      end

      # PATCH/PUT api/v1/roles/1
      def update
        if @role.update(role_params)
          render json: serialize_role
        else
          render json: { errors: @role.errors }, status: :unprocessable_entity
        end
      end

      # DELETE api/v1/roles/1
      def destroy
        @role.discard
        head :no_content
      end

      private

      def set_role
        @role = Role.kept.find(params[:id])
      end

      def role_params
        params.require(:role).permit(:name, :description)
      end

      def serialize_role
        RoleSerializer.new(@role).serializable_hash
      end
    end
  end
end
