astro_public_dir = Rails.root.join("../public")

if astro_public_dir.directory?
  Rails.application.config.middleware.insert_after ActionDispatch::Static, ActionDispatch::Static, astro_public_dir.to_s,
    headers: Rails.application.config.public_file_server.headers || {}
end
