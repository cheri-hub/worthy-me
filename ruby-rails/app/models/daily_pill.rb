# frozen_string_literal: true

class DailyPill < ApplicationRecord
  validates :content, presence: true
  validates :author, presence: true

  scope :random_pill, -> { order('RANDOM()').first }
end
