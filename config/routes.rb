require "sidekiq/web"

Rails.application.routes.draw do
  devise_for :users, controllers: { omniauth_callbacks: "users/omniauth_callbacks" }

  get "up" => "rails/health#show", as: :rails_health_check

  root "pages#home"

  authenticate :user do
    resource :dashboard, only: :show, controller: :dashboard
    resource :reports, only: :show
    resource :settings, only: [:show, :update] do
      post :sync, on: :collection
    end

    mount Sidekiq::Web => "/sidekiq" if Rails.env.development?
  end
end
