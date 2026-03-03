# frozen_string_literal: true

FactoryBot.define do
  factory :psyche_record do
    user
    psyche_state { :ego_state }
    recorded_at { Time.current }
  end
end
