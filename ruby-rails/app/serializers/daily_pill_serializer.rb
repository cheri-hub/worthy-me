# frozen_string_literal: true

class DailyPillSerializer
  include Alba::Resource

  attributes :id, :content, :author
end
