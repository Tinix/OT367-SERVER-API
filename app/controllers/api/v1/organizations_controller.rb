# frozen_string_literal: true

#
# organizations_controller.rb
# Copyright (C) 2023 Daniel Tinivella <tinix@debian>
#
# Distributed under terms of the MIT license.
#
module Api
  module V1
    class OrganizationsController < ApplicationController
      before_action :authenticate_with_token!, only: :create
      before_action :authorize_admin!, only: :create

      # GET api/v1/organizations/public
      def show
        @organization = Organization.kept.first!
        render json: OrganizationSerializer.new(@organization).serializable_hash
      end

      # POST api/v1/organizations/public
      def create
        @organization = Organization.create!(organization_params)
        render json: OrganizationSerializer.new(@organization).serializable_hash, status: :created
      end

      private

      def organization_params
        params.require(:organization).permit(:name, :email, :welcome_text, :address, :phone,
                                             :about_us_text, :image)
      end
    end
  end
end
