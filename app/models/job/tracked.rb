module Job::Tracked
  extend ActiveSupport::Concern

  DEFAULT_TRACKING_QUERY = "utm_source=sfruby"
  TRACKING_PARAM = /[\w.~-]+=(?:[\w.~+-]|%\h\h)*/
  TRACKING_QUERY = /\A#{TRACKING_PARAM}(?:&#{TRACKING_PARAM})*\z/

  included do
    normalizes :tracking_query, with: -> { it.strip.delete_prefix("?").presence }

    validates :tracking_query, format: {with: TRACKING_QUERY}, allow_nil: true
  end

  def apply_url
    uri = URI.parse(url)
    posting_params = uri.query.to_s.split("&")
    posting_names = posting_params.map { param_name(it) }
    added_params = (tracking_query || DEFAULT_TRACKING_QUERY).split("&").reject { posting_names.include?(param_name(it)) }
    uri.query = [*posting_params, *added_params].join("&")
    uri.to_s
  rescue URI::InvalidURIError
    url
  end

  private

  def param_name(param) = param.split("=", 2).first
end
