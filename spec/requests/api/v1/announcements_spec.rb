# frozen_string_literal: true

require 'rails_helper'

RSpec.describe 'GET /api/v1/announcements', type: :request do
  it 'lists kept announcements' do
    kept = create(:announcement)
    create(:announcement).discard

    get api_v1_announcements_url, as: :json

    expect(response).to have_http_status(:ok)
    expect(response.parsed_body['data'].pluck('id')).to eq([kept.id.to_s])
  end
end
