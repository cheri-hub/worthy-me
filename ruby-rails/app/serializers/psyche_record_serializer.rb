# frozen_string_literal: true

class PsycheRecordSerializer
  include Alba::Resource

  attributes :id, :psyche_state, :recorded_at
end
