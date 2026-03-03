# frozen_string_literal: true

RSpec.describe MagicBlockNotes::CreateNoteService do
  subject(:service) { described_class.new(user, params) }

  let(:user) { create(:user) }
  let(:params) { { text: 'Preciso ligar para o médico amanhã' } }

  describe '#call' do
    context 'with valid params' do
      it 'creates a magic block note' do
        result = service.call

        expect(result).to be_success
        expect(result.data).to be_a(MagicBlockNote)
        expect(result.data.text).to eq('Preciso ligar para o médico amanhã')
        expect(result.data.user).to eq(user)
      end

      it 'persists the note in the database' do
        expect { service.call }.to change(MagicBlockNote, :count).by(1)
      end
    end

    context 'with blank text' do
      let(:params) { { text: '' } }

      it 'returns failure' do
        result = service.call

        expect(result).to be_failure
        expect(result.errors).to be_present
      end
    end

    context 'without text param' do
      let(:params) { {} }

      it 'returns failure' do
        result = service.call

        expect(result).to be_failure
      end
    end
  end
end
