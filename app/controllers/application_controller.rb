class ApplicationController < ActionController::Base
  include Authenticated
  include Canonicalized

  allow_browser versions: :modern

  stale_when_importmap_changes
end
