# frozen_string_literal: true

module Api
  module V1
    class PsycheRecordsController < BaseController
      def index
        records = current_user.psyche_records.recent.limit(30)
        render json: { data: PsycheRecordSerializer.new(records).serialize }, status: :ok
      end

      def create
        result = PsycheRecords::CreateRecordService.new(current_user, record_params).call

        if result.success?
          render json: {
            data: PsycheRecordSerializer.new(result.data).serialize,
            micro_action: micro_action_for(result.data.psyche_state)
          }, status: :created
        else
          render json: { errors: result.errors }, status: :unprocessable_entity
        end
      end

      private

      def record_params
        params.require(:psyche_record).permit(:psyche_state)
      end

      def micro_action_for(state)
        I18n.t("psyche_records.micro_actions.#{state}")
      end
    end
  end
end
