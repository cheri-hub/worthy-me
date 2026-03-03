# frozen_string_literal: true

module Api
  module V1
    class WeekAnchorsController < BaseController
      def index
        anchors = current_user.week_anchors.current_week.recent
        render json: { data: WeekAnchorSerializer.new(anchors).serialize }, status: :ok
      end

      def promote_note
        result = WeekAnchors::PromoteNoteService.new(
          current_user,
          promote_params[:note_id],
          promote_params
        ).call

        if result.success?
          render json: { data: WeekAnchorSerializer.new(result.data).serialize },
                 status: :created
        else
          render json: { errors: result.errors }, status: :unprocessable_entity
        end
      end

      def destroy
        anchor = current_user.week_anchors.find(params[:id])
        authorize anchor
        anchor.destroy!
        head :no_content
      end

      private

      def promote_params
        params.require(:promotion).permit(:note_id, :desire_origin)
      end
    end
  end
end
