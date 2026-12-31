Rails.application.routes.draw do
  get "up", to: "rails/health#show", as: :rails_health_check

  draw :redirects

  get "robots.txt", to: "robots#show", as: :robots, format: false, defaults: {format: :text}
  get "sitemap.xml", to: "sitemaps#show", as: :sitemap, format: false, defaults: {format: :xml}
  get "llms.txt", to: "llms#show", as: :llms_txt, format: false, defaults: {format: :md}
  get "llms-full.txt", to: "llms#full", as: :llms_full_txt, format: false, defaults: {format: :md}
  get "index", to: "home#show", format: true, constraints: {format: :md}
  get "*page/index", format: true, constraints: {format: :md}, to: redirect { |_params, request|
    encoded_page_path = request.path.squeeze("/").delete_suffix("/index.md")
    ["#{encoded_page_path}.md", request.query_string.presence].compact.join("?")
  }

  namespace :api do
    resource :schema, only: :show

    concern :revisable do
      get :revisions, on: :member
    end

    resources :companies, :company_aliases, :host_profiles, :open_source_projects, :conferences, :people, :talks, :news_items, :news_item_reactions,
      :sponsor_tiers, :sponsorships, :sponsor_packages, :photo_albums, :conference_teams, :cloud_cards, :ticket_tiers, :jobs,
      :conference_days, :schedule_blocks, :schedule_block_slots, :conversation_groups, :conference_crew_members, :posts, :feedback_themes,
      only: %i[index show create update], concerns: :revisable
    resources :events, :feedbacks, only: %i[index show update], concerns: :revisable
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

  resources :recordings, only: %i[index edit update], path: "admin/recordings"
  resource :product_review, only: :show, path: "admin/product"
  resource :impersonation, only: %i[create destroy], path: "admin/impersonation"

  mount Marksmith::Engine => Marksmith.configuration.mount_path
  mount_avo

  resources :invitations, only: :show, path: "join", param: :code do
    resource :registration_request, only: :create, module: :recruiting
  end
  get "recruiting", to: redirect("/recruiting/candidates")
  namespace :recruiting do
    resource :registration, only: %i[new create]
    resources :candidates, only: %i[index show update]
    resources :jobs, only: %i[index new create edit update destroy], param: :slug
    resource :settings, only: %i[show update]
    resources :recruiters, only: [], param: :token do
      resource :unsubscription, only: %i[show create], module: nil, controller: "/recruiting/unsubscriptions"
    end
  end
  resources :profiles, only: :show, path: "p", param: :handle, constraints: {handle: /[A-Za-z0-9_-]+/}, format: false
  namespace :my do
    resource :profile, only: %i[show update]
    resource :account, only: %i[show destroy]
    resources :jobs, only: :index, param: :slug do
      resources :apply_clicks, only: :create
      resources :introductions, only: %i[new create]
      resources :marks, only: %i[update destroy], param: :kind, controller: "job_marks"
    end
    resources :job_alerts, only: %i[create destroy]
    resources :proposals, only: %i[index show edit update destroy], path: "talks"
    resources :introductions, only: %i[index destroy] do
      resource :outcome, only: %i[edit update], controller: "introduction_outcomes"
    end
    resources :feedbacks, only: %i[new create], path: "feedback"
    resources :feedback_answers, only: %i[new create]
    resources :emails, only: %i[create destroy]
    resources :email_confirmations, only: %i[show update], param: :token
  end

  resources :job_alerts, only: [], param: :token do
    resource :unsubscription, only: %i[show create]
  end

  resource :meetup, only: :show
  get "speak", to: "proposals#new", as: :new_proposal
  post "speak", to: "proposals#create", as: :proposals
  resources :jobs, only: :index
  get "jobs/post", to: redirect("/jobs")
  resources :videos, only: :index
  resources :news, only: :index
  get "2026", to: "conference_pages#conference_2026", as: :conference_2026
  get "speakers-2026", to: "conference_pages#speakers_2026", as: :speakers_2026
  get "schedule-2025", to: "conference_pages#schedule_2025", as: :schedule_2025
  get "speakers-2025", to: "conference_pages#speakers_2025", as: :speakers_2025
  get "sponsors-2025", to: "sponsor_pages#sponsors_2025", as: :sponsors_2025
  get "sponsor-2026", to: "sponsor_pages#sponsor_2026", as: :sponsor_2026
  get "sponsor-2027", to: "sponsor_pages#sponsor_2027", as: :sponsor_2027
  get "news/rss.xml", to: "news#rss", as: :news_rss, defaults: {format: :rss}
  get "blog/rss.xml", to: "posts#rss", as: :blog_rss, defaults: {format: :rss}
  resources :posts, only: %i[index show], path: "blog", param: :slug do
    resource :star, only: :create
  end
  get "stars/callback", to: "stars#callback", as: :stars_callback
  resources :blog_subscriptions, only: :create, param: :token do
    resource :unsubscription, only: %i[show create], controller: "blog_unsubscriptions"
  end
  resources :blog_confirmations, only: %i[show update], param: :token
  resources :startups, only: :index
  resources :photo_albums, only: :index, path: "photos"
  get "about", to: "pages#about"
  get "ruby-vs-python", to: "pages#ruby_vs_python", as: :ruby_vs_python
  get "why-ruby", to: "pages#why_ruby", as: :why_ruby
  get "contact", to: "pages#contact"
  get "host", to: "pages#host"
  get "scholarship", to: "pages#scholarship"
  get "privacy", to: "pages#privacy"
  get "cc", to: "pages#code_of_conduct", as: :code_of_conduct

  root "home#show"
end
