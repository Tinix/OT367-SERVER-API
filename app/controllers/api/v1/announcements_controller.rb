# frozen_string_literal: true

#
# announcements_controller.rb
# Copyright (C) 2024 Daniel Tinivella <tinix@debian>
#
# Distributed under terms of the MIT license.
#
module Api
  module V1
    class AnnouncementsController < ApplicationController
      # GET api/v1/announcements
      def index
        announcements = Announcement.kept.order(created_at: :desc).page(params[:page])
        render json: AnnouncementSerializer.new(announcements).serializable_hash
      end
    end
  end
end
