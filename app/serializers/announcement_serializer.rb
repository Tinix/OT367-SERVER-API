# frozen_string_literal: true

class AnnouncementSerializer
  include JSONAPI::Serializer

  attributes :name, :content, :category_id, :created_at
end
