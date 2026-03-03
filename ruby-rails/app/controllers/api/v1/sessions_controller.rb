# frozen_string_literal: true

module Api
  module V1
    class SessionsController < Devise::SessionsController
      respond_to :json

      private

      def respond_with(resource, _opts = {})
        render json: {
          message: I18n.t('devise.sessions.signed_in'),
          user: UserSerializer.new(resource).serialize
        }, status: :ok
      end

      def respond_to_on_destroy
        if request.headers['Authorization'].present?
          render json: { message: I18n.t('devise.sessions.signed_out') }, status: :ok
        else
          render json: { message: I18n.t('errors.unauthorized') }, status: :unauthorized
        end
      end
    end
  end
end
