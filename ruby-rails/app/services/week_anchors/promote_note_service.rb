# frozen_string_literal: true

module WeekAnchors
  class PromoteNoteService < ApplicationService
    MAX_ANCHORS_PER_WEEK = WeekAnchor.max_per_week

    def initialize(user, note_id, params)
      @user = user
      @note_id = note_id
      @params = params
    end

    def call
      return failure([I18n.t('errors.week_anchors.limit_reached')]) if limit_reached?

      note = @user.magic_block_notes.find(@note_id)

      anchor = @user.week_anchors.build(
        text: note.text,
        desire_origin: @params[:desire_origin],
        promoted_at: Time.current
      )

      ActiveRecord::Base.transaction do
        anchor.save!
        note.update!(promoted_at: Time.current)
      end

      success(anchor)
    rescue ActiveRecord::RecordNotFound
      failure([I18n.t('errors.magic_block_notes.not_found')])
    rescue ActiveRecord::RecordInvalid => e
      failure(e.record.errors.full_messages)
    end

    private

    attr_reader :user, :note_id, :params

    def limit_reached?
      @user.week_anchors.current_week.count >= MAX_ANCHORS_PER_WEEK
    end
  end
end
