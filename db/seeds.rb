# frozen_string_literal: true

# Development seed data. Run with `bin/rails db:seed`.
# The admin password can be overridden with the ADMIN_PASSWORD env variable.

admin_role = Role.create_with(description: 'administrator role').find_or_create_by!(name: 'admin')
Role.create_with(description: 'application user').find_or_create_by!(name: 'user')

User.find_or_create_by!(email: 'admin@example.com') do |user|
  user.first_name = 'Admin'
  user.last_name = 'User'
  user.password = ENV.fetch('ADMIN_PASSWORD', 'password123')
  user.role = admin_role
end

Organization.find_or_create_by!(email: 'contact@ot367.org') do |organization|
  organization.name = 'OT367'
  organization.welcome_text = 'Welcome to our organization!'
  organization.address = '123 Main Street'
  organization.about_us_text = 'A non-profit organization helping the community.'
end

Category.find_or_create_by!(name: 'News') do |category|
  category.description = 'Latest news from the organization'
end

puts 'Seed data loaded.'
