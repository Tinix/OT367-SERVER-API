# frozen_string_literal: true

require 'rails_helper'

RSpec.describe 'POST /api/v1/categories', type: :request do
  let(:admin) { create(:user, :admin) }

  it 'creates a category as admin' do
    expect do
      post api_v1_categories_url,
           params: { category: { name: 'Events', description: 'All events' } },
           headers: auth_headers_for(admin), as: :json
    end.to change(Category, :count).by(1)
    expect(response).to have_http_status(:created)
  end

  it 'returns errors with invalid params' do
    post api_v1_categories_url, params: { category: { name: 'x' } },
                                headers: auth_headers_for(admin), as: :json
    expect(response).to have_http_status(:unprocessable_entity)
  end

  it 'forbids regular users' do
    post api_v1_categories_url, params: { category: { name: 'Events' } },
                                headers: auth_headers_for(create(:user)), as: :json
    expect(response).to have_http_status(:forbidden)
  end
end
