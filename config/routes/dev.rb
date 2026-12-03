namespace :dev do
  if Rails.application.config.action_mailer.delivery_method == :letter_opener_web
    mount LetterOpenerWeb::Engine, at: "/letters"
  end

  mount MissionControl::Jobs::Engine, at: "/jobs"

  if Rails.application.config.lookbook_enabled
    # Don't make ReActionView slot requests 5xx
    get "/lookbook/*path", to: ->(_env) { [406, {}, []] }, constraints: ->(request) { request.format.symbol == ReActionView::Slots::FORMAT }

    mount Lookbook::Engine, at: "/lookbook"
  end
end
