unlisted_files = %w[/sfruby-2027-prospectus.pdf /sfruby_prospectus.pdf]

Rails.application.config.middleware.insert_before ActionDispatch::Static, Rack::Static,
  root: Rails.public_path.to_s, urls: unlisted_files, cascade: true,
  header_rules: [[:all, {**Rails.application.config.public_file_server.headers.to_h, "x-robots-tag" => "noindex, nofollow"}]]
