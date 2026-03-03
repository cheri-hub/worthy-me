# frozen_string_literal: true

class WeekAnchorSerializer
  include Alba::Resource

  attributes :id, :text, :desire_origin, :promoted_at
end
