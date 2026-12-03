Rails.application.routes.draw do
  # Reveal health status on /up that returns 200 if the app boots with no exceptions, otherwise 500.
  get "up", to: "rails/health#show", as: :rails_health_check

  namespace :auth do
    get "sign_in", to: "sessions#new"
    delete "sign_out", to: "sessions#destroy"

    resources :magic_links, only: [:create, :show]
    resources :registrations, only: [:new, :create]

    get "failure", to: "omniauth#failure"
    get ":provider/callback", to: "omniauth#create", as: :oauth_callback
    post ":provider/callback", to: "omniauth#create"
    # Served by the OmniAuth middleware; declared to have a named route
    post ":provider", to: ->(_env) { [404, {}, ["Not Found"]] }, as: :oauth
  end

  draw :dev

  # Admin panel (see config/initializers/avo.rb)
  mount_avo

  root "home#show"
end
