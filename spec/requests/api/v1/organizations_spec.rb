# frozen_string_literal: true

require 'rails_helper'

RSpec.describe '/api/v1/organizations/public', type: :request do
  let(:admin) { create(:user, :admin) }

  describe 'GET' do
    it 'returns the public organization data' do
      organization = create(:organization)
      get api_v1_organizations_public_url, as: :json
      expect(response).to have_http_status(:ok)
      expect(response.parsed_body.dig('data', 'attributes', 'name')).to eq(organization.name)
    end

    it 'returns not found when there is no organization' do
      get api_v1_organizations_public_url, as: :json
      expect(response).to have_http_status(:not_found)
    end
  end

  describe 'POST' do
    let(:params) { { organization: attributes_for(:organization) } }

    it 'creates an organization as admin' do
      post api_v1_organizations_public_url, params:, headers: auth_headers_for(admin),
                                            as: :json
      expect(response).to have_http_status(:created)
    end

    it 'requires authentication' do
      post api_v1_organizations_public_url, params:, as: :json
      expect(response).to have_http_status(:unauthorized)
    end
  end
end
