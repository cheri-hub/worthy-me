# frozen_string_literal: true

module Api
  module V1
    class MagicBlockNotesController < BaseController
      def index
        notes = MagicBlockNotes::ListQuery.new(current_user, filter_params).call
        pagy, records = pagy(notes)

        render json: {
          data: MagicBlockNoteSerializer.new(records).serialize,
          meta: pagy_metadata(pagy)
        }, status: :ok
      end

      def create
        result = MagicBlockNotes::CreateNoteService.new(current_user, note_params).call

        if result.success?
          render json: { data: MagicBlockNoteSerializer.new(result.data).serialize },
                 status: :created
        else
          render json: { errors: result.errors }, status: :unprocessable_entity
        end
      end

      def destroy
        note = current_user.magic_block_notes.find(params[:id])
        authorize note
        note.destroy!
        head :no_content
      end

      private

      def note_params
        params.require(:note).permit(:text)
      end

      def filter_params
        params.permit(:sort_by, :sort_dir, :per_page)
      end
    end
  end
end
