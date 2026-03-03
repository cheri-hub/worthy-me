# frozen_string_literal: true

class PsycheRecord < ApplicationRecord
  belongs_to :user

  enum :psyche_state, { id_state: 0, ego_state: 1, superego_state: 2 }

  validates :psyche_state, presence: true
  validates :recorded_at, presence: true

  scope :recent, -> { order(recorded_at: :desc) }
  scope :this_week, -> { where(recorded_at: Time.current.beginning_of_week..) }
  scope :today, -> { where(recorded_at: Time.current.beginning_of_day..) }

  before_validation :set_recorded_at, on: :create

  private

  def set_recorded_at
    self.recorded_at ||= Time.current
  end
end
