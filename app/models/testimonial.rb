# frozen_string_literal: true

# == Schema Information
#
# Table name: testimonials
#
#  id         :bigint           not null, primary key
#  content    :text
#  name       :string
#  created_at :datetime         not null
#  updated_at :datetime         not null
#
class Testimonial < ApplicationRecord
  has_one_attached :image

  # Validations
  validates :name, presence: true, length: { minimum: 2 }
  validates :content, presence: true, length: { minimum: 2 }
end
