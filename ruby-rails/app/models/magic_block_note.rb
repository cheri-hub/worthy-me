# frozen_string_literal: true

class MagicBlockNote < ApplicationRecord
  belongs_to :user

  validates :text, presence: true, length: { maximum: 5000 }

  scope :recent, -> { order(created_at: :desc) }
  scope :not_promoted, -> { where(promoted_at: nil) }
end
