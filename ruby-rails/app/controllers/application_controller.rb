# frozen_string_literal: true

class ApplicationController < ActionController::API
  include Pundit::Authorization

  rescue_from Pundit::NotAuthorizedError, with: :handle_unauthorized
  rescue_from ActiveRecord::RecordNotFound, with: :handle_not_found

  private

  def handle_unauthorized
    render json: { error: I18n.t('errors.unauthorized') }, status: :forbidden
  end

  def handle_not_found
    render json: { error: I18n.t('errors.not_found') }, status: :not_found
  end
end
