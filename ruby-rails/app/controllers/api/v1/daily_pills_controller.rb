# frozen_string_literal: true

module Api
  module V1
    class DailyPillsController < BaseController
      def today
        pill = DailyPill.random_pill

        if pill
          render json: { data: DailyPillSerializer.new(pill).serialize }, status: :ok
        else
          render json: { error: I18n.t('errors.daily_pills.not_found') }, status: :not_found
        end
      end
    end
  end
end
