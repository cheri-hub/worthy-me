# frozen_string_literal: true

RSpec.describe WeekAnchors::PromoteNoteService do
  subject(:service) { described_class.new(user, note.id, params) }

  let(:user) { create(:user) }
  let(:note) { create(:magic_block_note, user: user, text: 'Meditar pela manhã') }
  let(:params) { { desire_origin: 'internal' } }

  describe '#call' do
    context 'with valid params' do
      it 'promotes note to week anchor' do
        result = service.call

        expect(result).to be_success
        expect(result.data).to be_a(WeekAnchor)
        expect(result.data.text).to eq('Meditar pela manhã')
        expect(result.data.desire_origin).to eq('internal')
        expect(result.data.promoted_at).to be_present
      end

      it 'marks the note as promoted' do
        service.call
        expect(note.reload.promoted_at).to be_present
      end

      it 'creates a new week anchor' do
        expect { service.call }.to change(WeekAnchor, :count).by(1)
      end
    end

    context 'when weekly limit is reached' do
      before do
        create_list(:week_anchor, 5, user: user, promoted_at: Time.current)
      end

      it 'returns failure' do
        result = service.call

        expect(result).to be_failure
        expect(result.errors.first).to include('limite')
      end
    end

    context 'when note does not exist' do
      subject(:service) { described_class.new(user, 'nonexistent-id', params) }

      it 'returns failure' do
        result = service.call

        expect(result).to be_failure
        expect(result.errors).to be_present
      end
    end
  end
end
