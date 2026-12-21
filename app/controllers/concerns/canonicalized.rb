module Canonicalized
  extend ActiveSupport::Concern

  included do
    helper_method :canonical_url, :on_canonical_host?
    after_action :keep_out_of_search_index, unless: :on_canonical_host?
  end

  private

  def canonical_url(path = SitePage.html_path(request.path)) = AppConfig.canonical_url(path)

  def on_canonical_host? = request.host == AppConfig.canonical_host

  def keep_out_of_search_index
    response.headers["x-robots-tag"] = "noindex, nofollow"
  end
end
