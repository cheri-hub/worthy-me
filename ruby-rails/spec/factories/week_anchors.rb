# frozen_string_literal: true

FactoryBot.define do
  factory :week_anchor do
    user
    text { Faker::Lorem.sentence }
    desire_origin { :internal }
    promoted_at { Time.current }
  end
end
