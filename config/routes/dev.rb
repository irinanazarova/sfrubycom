namespace :dev do
  if Rails.application.config.action_mailer.delivery_method == :letter_opener_web
    mount LetterOpenerWeb::Engine, at: "/letters"
  end

  mount MissionControl::Jobs::Engine, at: "/jobs"

  if Rails.application.config.lookbook_enabled
    reactionview_slot_request = ->(request) { request.format.symbol == ReActionView::Slots::FORMAT }
    not_acceptable = ->(_env) { [406, {}, []] }
    get "/lookbook/*path", to: not_acceptable, constraints: reactionview_slot_request

    mount Lookbook::Engine, at: "/lookbook"
  end
end
