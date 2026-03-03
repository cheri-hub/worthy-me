# frozen_string_literal: true

RSpec.describe MagicBlockNote, type: :model do
  subject(:note) { build(:magic_block_note) }

  describe 'associations' do
    it { is_expected.to belong_to(:user) }
  end

  describe 'validations' do
    it { is_expected.to validate_presence_of(:text) }
    it { is_expected.to validate_length_of(:text).is_at_most(5000) }
  end

  describe 'scopes' do
    describe '.recent' do
      it 'orders by created_at descending' do
        user = create(:user)
        old_note = create(:magic_block_note, user: user, created_at: 2.days.ago)
        new_note = create(:magic_block_note, user: user, created_at: 1.hour.ago)

        expect(described_class.recent.first).to eq(new_note)
        expect(described_class.recent.last).to eq(old_note)
      end
    end

    describe '.not_promoted' do
      it 'excludes promoted notes' do
        user = create(:user)
        promoted_note = create(:magic_block_note, user: user, promoted_at: Time.current)
        unpromoted_note = create(:magic_block_note, user: user)

        expect(described_class.not_promoted).to include(unpromoted_note)
        expect(described_class.not_promoted).not_to include(promoted_note)
      end
    end
  end
end
