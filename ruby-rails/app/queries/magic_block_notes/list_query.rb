# frozen_string_literal: true

module MagicBlockNotes
  class ListQuery
    ALLOWED_SORT_COLUMNS = %w[created_at text].freeze
    DEFAULT_SORT_COLUMN = 'created_at'
    DEFAULT_SORT_DIRECTION = 'desc'

    def initialize(user, params = {})
      @user = user
      @params = params
    end

    def call
      scope = @user.magic_block_notes.not_promoted
      apply_sorting(scope)
    end

    private

    def apply_sorting(scope)
      column = @params.fetch(:sort_by, DEFAULT_SORT_COLUMN)
      direction = @params.fetch(:sort_dir, DEFAULT_SORT_DIRECTION)

      return scope.recent unless ALLOWED_SORT_COLUMNS.include?(column.to_s)

      scope.order(column => direction)
    end
  end
end
