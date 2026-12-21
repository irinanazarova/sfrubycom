Rails.application.routes.draw do
  get "up", to: "rails/health#show", as: :rails_health_check

  namespace :auth do
    get "sign_in", to: "sessions#new"
    delete "sign_out", to: "sessions#destroy"

    resources :magic_links, only: [:create, :show]
    resources :registrations, only: [:new, :create]

    get "failure", to: "omniauth#failure"
    get ":provider/callback", to: "omniauth#create", as: :oauth_callback
    post ":provider/callback", to: "omniauth#create"

    served_by_omniauth_middleware = ->(_env) { [404, {}, ["Not Found"]] }
    post ":provider", to: served_by_omniauth_middleware, as: :oauth
  end

  draw :dev

  mount_avo

  resource :meetup, only: :show
  resources :jobs, only: :index
  resources :videos, only: :index
  resources :startups, only: :index

  root "home#show"
end
