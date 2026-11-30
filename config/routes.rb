# frozen_string_literal: true

Rails.application.routes.draw do
  # Reveal health status on /up that returns 200 if the app boots with no exceptions, otherwise 500.
  # Can be used by load balancers and uptime monitors to verify that the app is live.
  get 'up' => 'rails/health#show', as: :rails_health_check

  namespace :api, defaults: { format: :json } do
    namespace :v1 do
      post 'auth/register', to: 'users#create'
      post 'auth/login', to: 'auth#create'

      get 'organizations/public', to: 'organizations#show'
      post 'organizations/public', to: 'organizations#create'

      resources :announcements, only: %i[index]
      resources :categories, only: %i[create]
      resources :roles
    end
  end
end
