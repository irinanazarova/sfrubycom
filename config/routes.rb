Rails.application.routes.draw do
  get "up", to: "rails/health#show", as: :rails_health_check

  draw :redirects

  get "robots.txt", to: "robots#show", as: :robots, format: false, defaults: {format: :text}
  get "sitemap.xml", to: "sitemaps#show", as: :sitemap, format: false, defaults: {format: :xml}
  get "llms.txt", to: "llms#show", as: :llms_txt, format: false, defaults: {format: :md}
  get "llms-full.txt", to: "llms#full", as: :llms_full_txt, format: false, defaults: {format: :md}
  get "index", to: "home#show", format: true, constraints: {format: :md}
  get "*page/index", format: true, constraints: {format: :md}, to: redirect { |params, request|
    ["/#{params[:page]}.md", request.query_string.presence].compact.join("?")
  }

  namespace :api do
    resource :schema, only: :show

    concern :revisable do
      get :revisions, on: :member
    end

    resources :companies, :company_aliases, :host_profiles, :open_source_projects, :conferences, :people, :talks, :news_items, :news_item_reactions,
      :sponsor_tiers, :sponsorships, :sponsor_packages,
      only: %i[index show create update], concerns: :revisable
    resources :events, only: %i[index show update], concerns: :revisable
  end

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
  resources :news, only: :index
  get "sponsors-2025", to: "sponsor_pages#sponsors_2025", as: :sponsors_2025
  get "sponsor-2026", to: "sponsor_pages#sponsor_2026", as: :sponsor_2026
  get "sponsor-2027", to: "sponsor_pages#sponsor_2027", as: :sponsor_2027
  get "news/rss.xml", to: "news#rss", as: :news_rss, defaults: {format: :rss}
  resources :startups, only: :index

  root "home#show"
end
