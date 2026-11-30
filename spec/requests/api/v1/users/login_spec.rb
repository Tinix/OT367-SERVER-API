# frozen_string_literal: true

require 'rails_helper'

RSpec.describe 'POST /api/v1/auth/login', type: :request do
  let(:password) { 'secret123' }
  let!(:user) { create(:user, password:) }

  it 'returns the user and a valid token with correct credentials' do
    post api_v1_auth_login_url, params: { user: { email: user.email, password: } },
                                as: :json

    expect(response).to have_http_status(:ok)
    token = response.parsed_body['token']
    expect(JsonWebToken.decode(token)[:user_id]).to eq(user.id)
  end

  it 'returns unauthorized with a wrong password' do
    post api_v1_auth_login_url, params: { user: { email: user.email, password: 'wrong' } },
                                as: :json

    expect(response).to have_http_status(:unauthorized)
  end

  it 'returns unauthorized with an unknown email' do
    post api_v1_auth_login_url, params: { user: { email: 'nobody@example.com', password: } },
                                as: :json

    expect(response).to have_http_status(:unauthorized)
  end

  it 'returns bad request without the user key' do
    post api_v1_auth_login_url, params: { email: user.email }, as: :json

    expect(response).to have_http_status(:bad_request)
  end
end
