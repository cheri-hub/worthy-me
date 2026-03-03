# frozen_string_literal: true

class ApplicationService
  protected

  def success(data = nil)
    Result.new(success: true, data: data, errors: [])
  end

  def failure(errors)
    errors = Array.wrap(errors)
    Result.new(success: false, data: nil, errors: errors)
  end

  Result = Struct.new(:success, :data, :errors, keyword_init: true) do
    def success? = success
    def failure? = !success
  end
end
