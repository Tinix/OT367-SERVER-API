# frozen_string_literal: true

#
# categories_controller.rb
# Copyright (C) 2024 Daniel Tinivella <tinix@debian>
#
# Distributed under terms of the MIT license.
#
module Api
  module V1
    class CategoriesController < ApplicationController
      before_action :authenticate_with_token!
      before_action :authorize_admin!

      # POST api/v1/categories
      def create
        @category = Category.create!(category_params)
        render json: CategorySerializer.new(@category).serializable_hash, status: :created
      end

      private

      def category_params
        params.require(:category).permit(:name, :description, :image)
      end
    end
  end
end
