class ApplicationController < ActionController::Base
  include Authenticated
  include Canonicalized
  include MarkdownNegotiated

  allow_browser versions: :modern

  stale_when_importmap_changes
end
