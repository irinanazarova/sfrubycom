# While the Astro site and this app live side by side, the images, fonts and sprites stay in the
# repository's public/ (one level up) and this app serves them from there. At cutover the files move
# into this app's public/ and this initializer goes.
shared_public = Rails.root.join("../public")

if shared_public.directory?
  Rails.application.config.middleware.insert_after ActionDispatch::Static, ActionDispatch::Static, shared_public.to_s,
    headers: Rails.application.config.public_file_server.headers || {}
end
