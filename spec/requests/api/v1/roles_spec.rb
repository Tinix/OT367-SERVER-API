# frozen_string_literal: true

require 'rails_helper'

RSpec.describe '/api/v1/roles', type: :request do
  let!(:admin) { create(:user, :admin) }
  let(:headers) { auth_headers_for(admin) }
  let!(:role) { create(:role) }

  describe 'authorization' do
    it 'rejects requests without a token' do
      get api_v1_roles_url, as: :json
      expect(response).to have_http_status(:unauthorized)
    end

    it 'rejects non admin users' do
      get api_v1_roles_url, headers: auth_headers_for(create(:user)), as: :json
      expect(response).to have_http_status(:forbidden)
    end
  end

  describe 'GET /index' do
    it 'lists kept roles' do
      get api_v1_roles_url, headers:, as: :json
      expect(response).to have_http_status(:ok)
      expect(response.parsed_body['data'].pluck('id')).to include(role.id.to_s)
    end
  end

  describe 'GET /show' do
    it 'returns the role' do
      get api_v1_role_url(role), headers:, as: :json
      expect(response.parsed_body.dig('data', 'attributes', 'name')).to eq(role.name)
    end

    it 'returns not found for a missing role' do
      get api_v1_role_url(0), headers:, as: :json
      expect(response).to have_http_status(:not_found)
    end
  end

  describe 'POST /create' do
    it 'creates a role' do
      expect do
        post api_v1_roles_url, params: { role: { name: 'editor', description: 'can edit' } },
                               headers:, as: :json
      end.to change(Role, :count).by(1)
      expect(response).to have_http_status(:created)
    end

    it 'returns errors with invalid params' do
      post api_v1_roles_url, params: { role: { name: '' } }, headers:, as: :json
      expect(response).to have_http_status(:unprocessable_entity)
    end
  end

  describe 'PATCH /update' do
    it 'updates the role' do
      patch api_v1_role_url(role), params: { role: { name: 'updated' } }, headers:,
                                   as: :json
      expect(role.reload.name).to eq('updated')
    end
  end

  describe 'DELETE /destroy' do
    it 'soft deletes the role' do
      delete api_v1_role_url(role), headers:, as: :json
      expect(response).to have_http_status(:no_content)
      expect(role.reload).to be_discarded
    end
  end
end
