# frozen_string_literal: true

Rails.application.routes.draw do
  devise_for :users,
             controllers: {
               sessions: 'api/v1/sessions',
               registrations: 'api/v1/registrations'
             }

  namespace :api do
    namespace :v1 do
      resources :magic_block_notes, only: %i[index create destroy]
      resources :week_anchors, only: %i[index create update destroy] do
        collection do
          post :promote_note
        end
      end
      resources :psyche_records, only: %i[index create]
      resources :daily_pills, only: %i[show] do
        collection do
          get :today
        end
      end
    end
  end

  get 'up' => 'rails/health#show', as: :rails_health_check
end
