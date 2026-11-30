# frozen_string_literal: true

# == Schema Information
#
# Table name: announcements
#
#  id           :bigint           not null, primary key
#  content      :text             not null
#  discarded_at :datetime
#  name         :string           not null
#  created_at   :datetime         not null
#  updated_at   :datetime         not null
#  category_id  :bigint           not null
#
# Indexes
#
#  index_announcements_on_category_id   (category_id)
#  index_announcements_on_discarded_at  (discarded_at)
#
# Foreign Keys
#
#  fk_rails_...  (category_id => categories.id)
#
FactoryBot.define do
  factory :announcement do
    name { Faker::Lorem.sentence(word_count: 3) }
    content { Faker::Lorem.paragraph }
    category

    after(:build) do |announcement|
      announcement.image.attach(
        io: Rails.root.join('spec/factories_files/test.png').open,
        filename: 'test.png', content_type: 'image/png'
      )
    end
  end
end
