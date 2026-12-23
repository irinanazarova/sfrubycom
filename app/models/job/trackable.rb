module Job::Trackable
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
    uri.query = tracked_params(uri.query.to_s.split("&")).join("&")
    uri.to_s
  rescue URI::InvalidURIError
    url
  end

  private

  def tracked_params(posting_params)
    return [*posting_params, *params_missing_from(posting_params, DEFAULT_TRACKING_QUERY.split("&"))] unless tracking_query

    chosen_params = tracking_query.split("&")
    [*params_missing_from(chosen_params, posting_params), *chosen_params]
  end

  def params_missing_from(present_params, params)
    present_names = present_params.map { param_name(it) }
    params.reject { present_names.include?(param_name(it)) }
  end

  def param_name(param) = param.split("=", 2).first
end
