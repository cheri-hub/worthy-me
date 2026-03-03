# frozen_string_literal: true

FactoryBot.define do
  factory :magic_block_note do
    user
    text { Faker::Lorem.paragraph(sentence_count: 2) }
    promoted_at { nil }
  end
end
