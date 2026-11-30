# frozen_string_literal: true

# == Schema Information
#
# Table name: users
#
#  id              :bigint           not null, primary key
#  discarded_at    :datetime
#  email           :string           not null
#  first_name      :string           not null
#  last_name       :string           not null
#  password_digest :string           not null
#  created_at      :datetime         not null
#  updated_at      :datetime         not null
#  role_id         :bigint           not null
#
# Indexes
#
#  index_users_on_discarded_at  (discarded_at)
#  index_users_on_email         (email) UNIQUE
#  index_users_on_role_id       (role_id)
#
# Foreign Keys
#
#  fk_rails_...  (role_id => roles.id)
#
FactoryBot.define do
  factory :user do
    first_name { Faker::Name.first_name[0, 15].ljust(2, 'x') }
    last_name { Faker::Name.last_name[0, 15].ljust(2, 'x') }
    password { Faker::Internet.password(min_length: 6, max_length: 15) }
    email { Faker::Internet.unique.email }

    after(:build) do |user|
      user.image.attach(
        io: Rails.root.join('spec/factories_files/user_icon.jpg').open,
        filename: 'user_icon.jpg',
        content_type: 'image/jpg'
      )
    end

    role

    trait :admin do
      role { Role.find_by(name: 'admin') || association(:role, :admin) }
    end
  end
end
