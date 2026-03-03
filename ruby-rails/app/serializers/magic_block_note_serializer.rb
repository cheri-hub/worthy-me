# frozen_string_literal: true

class MagicBlockNoteSerializer
  include Alba::Resource

  attributes :id, :text, :created_at

  attribute :promoted, &:promoted?

  private

  def promoted?(note)
    note.promoted_at.present?
  end
end
