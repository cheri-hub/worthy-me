# frozen_string_literal: true

module PsycheRecords
  class CreateRecordService < ApplicationService
    def initialize(user, params)
      @user = user
      @params = params
    end

    def call
      record = @user.psyche_records.build(
        psyche_state: @params[:psyche_state],
        recorded_at: Time.current
      )

      if record.save
        success(record)
      else
        failure(record.errors.full_messages)
      end
    end

    private

    attr_reader :user, :params
  end
end
