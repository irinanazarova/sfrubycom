module GuestCached
  extend ActiveSupport::Concern

  GUEST_CACHE_TTL = 1.minute

  included do
    before_action :send_no_session_cookie, if: :cacheable_request?
    after_action :let_proxy_cache, if: :cacheable_request?
  end

  private

  def cacheable_request?
    request.get? && request.cookies.empty? && request.query_string.empty? && proxy_sees_canonical_host? && !turbo_frame_request?
  end

  def proxy_sees_canonical_host? = on_canonical_host? && request.get_header("HTTP_HOST").to_s.split(":").first == AppConfig.canonical_host

  def send_no_session_cookie
    request.session_options[:skip] = true
  end

  def let_proxy_cache
    return unless response.ok?

    append_header("vary", "Cookie")
    expires_in 0, public: true, "s-maxage": GUEST_CACHE_TTL.to_i
  end
end
