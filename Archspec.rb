source "app/**/*.rb"
source "config/configs/**/*.rb"

architecture :layered, layers: {
  presentation: %w[
    app/controllers/**/*.rb
    app/helpers/**/*.rb
    app/avo/**/*.rb
    app/components/**/*.rb
  ],
  application: %w[
    app/agents/**/*.rb
    app/forms/**/*.rb
    app/jobs/**/*.rb
    app/mailers/**/*.rb
    app/notifiers/**/*.rb
    app/policies/**/*.rb
  ],
  domain: %w[
    app/models/**/*.rb
    config/configs/**/*.rb
  ],
  infrastructure: %w[
    app/lib/**/*.rb
  ]
}

application.cannot_call :render, :redirect_to, :session, :cookies, :flash,
  receiver: :none
component(:forms, in: "app/forms/**/*.rb")
  .cannot_call(:params, receiver: :none, because: "controllers pass plain values; mailers use `params` for their arguments")
domain.cannot_call :render, :redirect_to, :params, :session, :cookies, :flash,
  receiver: :none

domain.cannot_reference_constants "Current"

component(:vendor_folders, in: "app/{sidekiq,temporal,redis,stripe,kafka,imgproxy}/**/*.rb")
  .must_be_empty(because: "vendor code goes one level deeper, e.g. app/clients/imgproxy/")
