# frozen_string_literal: true

#
# auth_spec.rb
# Copyright (C) 2024 Daniel Tinivella <tinix@debian>
#
# Distributed under terms of the MIT license.
#
require 'rails_helper'

RSpec.describe 'POST /api/v1/auth/register', type: :request do
  let(:valid_attributes) { attributes_for(:user) }

  let(:invalid_attributes) { attributes_for(:user).merge(first_name: nil) }

  let(:valid_headers) { {} }

  describe 'POST /create' do
    context 'with valid parameters' do
      it 'returns http created' do
        post api_v1_auth_register_url,
             params: { user: valid_attributes },
             headers: valid_headers, as: :json
        expect(response).to have_http_status(:created)
      end

      it 'creates a new User' do
        expect do
          post api_v1_auth_register_url,
               params: { user: valid_attributes },
               headers: valid_headers, as: :json
        end.to change(User, :count).by(1)
      end

      it 'renders a JSON response with the new user' do
        post api_v1_auth_register_url,
             params: { user: valid_attributes },
             headers: valid_headers, as: :json
        expect(response.content_type).to match(a_string_including('application/json'))
      end

      it 'returns a token for the new user' do
        post api_v1_auth_register_url,
             params: { user: valid_attributes },
             headers: valid_headers, as: :json
        expect(JsonWebToken.decode(response.parsed_body['token'])[:user_id]).to eq(User.last.id)
      end

      it 'enqueues the signup email' do
        expect do
          post api_v1_auth_register_url,
               params: { user: valid_attributes },
               headers: valid_headers, as: :json
        end.to have_enqueued_mail(UserNotifierMailer, :send_signup_email)
      end
    end

    context 'with invalid parameters' do
      it 'returns http unproccesable entity' do
        post api_v1_auth_register_url,
             params: { user: invalid_attributes },
             headers: valid_headers, as: :json
        expect(response).to have_http_status(:unprocessable_entity)
      end

      it 'does not create a new User' do
        expect do
          post api_v1_auth_register_url,
               params: { user: invalid_attributes }, as: :json
        end.not_to change(User, :count)
      end

      it 'renders a JSON response with errors for the new user' do
        post api_v1_auth_register_url,
             params: { user: invalid_attributes },
             headers: valid_headers, as: :json
        expect(response.content_type).to include('application/json')
      end
    end
  end
end
