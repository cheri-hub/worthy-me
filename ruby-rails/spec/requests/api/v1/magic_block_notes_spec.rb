# frozen_string_literal: true

RSpec.describe 'Api::V1::MagicBlockNotes', type: :request do
  let(:user) { create(:user) }
  let(:headers) { auth_headers(user) }

  describe 'GET /api/v1/magic_block_notes' do
    before { create_list(:magic_block_note, 3, user: user) }

    it 'returns unpromoted notes' do
      get '/api/v1/magic_block_notes', headers: headers

      expect(response).to have_http_status(:ok)
      expect(json_body['data'].length).to eq(3)
    end

    it 'requires authentication' do
      get '/api/v1/magic_block_notes'
      expect(response).to have_http_status(:unauthorized)
    end
  end

  describe 'POST /api/v1/magic_block_notes' do
    let(:valid_params) { { note: { text: 'Lembrar de ligar para a mãe' } } }

    it 'creates a note' do
      expect {
        post '/api/v1/magic_block_notes', params: valid_params, headers: headers, as: :json
      }.to change(MagicBlockNote, :count).by(1)

      expect(response).to have_http_status(:created)
      expect(json_body['data']['text']).to eq('Lembrar de ligar para a mãe')
    end

    it 'returns errors with invalid params' do
      post '/api/v1/magic_block_notes', params: { note: { text: '' } }, headers: headers, as: :json

      expect(response).to have_http_status(:unprocessable_entity)
      expect(json_body['errors']).to be_present
    end
  end

  describe 'DELETE /api/v1/magic_block_notes/:id' do
    let!(:note) { create(:magic_block_note, user: user) }

    it 'deletes the note' do
      expect {
        delete "/api/v1/magic_block_notes/#{note.id}", headers: headers
      }.to change(MagicBlockNote, :count).by(-1)

      expect(response).to have_http_status(:no_content)
    end
  end

  private

  def json_body
    JSON.parse(response.body)
  end
end
