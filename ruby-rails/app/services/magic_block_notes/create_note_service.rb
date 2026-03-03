# frozen_string_literal: true

module MagicBlockNotes
  class CreateNoteService < ApplicationService
    def initialize(user, params)
      @user = user
      @params = params
    end

    def call
      note = @user.magic_block_notes.build(text: @params[:text])

      if note.save
        success(note)
      else
        failure(note.errors.full_messages)
      end
    end

    private

    attr_reader :user, :params
  end
end
