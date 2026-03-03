# frozen_string_literal: true

class WeekAnchor < ApplicationRecord
  belongs_to :user

  enum :desire_origin, { internal: 0, external: 1 }

  validates :text, presence: true, length: { maximum: 1000 }
  validates :desire_origin, presence: true
  validates :promoted_at, presence: true

  scope :current_week, -> { where(promoted_at: Time.current.beginning_of_week..) }
  scope :recent, -> { order(promoted_at: :desc) }

  def self.max_per_week = 5
end
