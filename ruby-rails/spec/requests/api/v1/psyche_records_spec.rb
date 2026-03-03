# frozen_string_literal: true

RSpec.describe 'Api::V1::PsycheRecords', type: :request do
  let(:user) { create(:user) }
  let(:headers) { auth_headers(user) }

  describe 'POST /api/v1/psyche_records' do
    it 'creates a record and returns micro action' do
      post '/api/v1/psyche_records',
           params: { psyche_record: { psyche_state: 'ego_state' } },
           headers: headers,
           as: :json

      expect(response).to have_http_status(:created)
      expect(json_body['data']['psyche_state']).to eq('ego_state')
      expect(json_body['micro_action']).to be_present
    end

    it 'creates an id_state record' do
      post '/api/v1/psyche_records',
           params: { psyche_record: { psyche_state: 'id_state' } },
           headers: headers,
           as: :json

      expect(response).to have_http_status(:created)
      expect(json_body['micro_action']).to include('Respire')
    end
  end

  private

  def json_body
    JSON.parse(response.body)
  end
end
