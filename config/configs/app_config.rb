class AppConfig < ApplicationConfig
  OAUTH_REGISTRATIONS = %w[open domains closed].freeze

  attr_config :host, :port, :asset_host, :canonical_host, :plausible_domain,
    app_name: "SF Ruby",
    time_zone: "America/Los_Angeles",
    oauth_registration: "closed",
    oauth_registration_domains: [],
    magic_link_ttl_minutes: 60,
    invitation_ttl_days: 7

  coerce_types port: :integer,
    oauth_registration_domains: {type: :string, array: true},
    magic_link_ttl_minutes: :integer, invitation_ttl_days: :integer

  on_load do
    raise_validation_error "time_zone must be a time zone name (for example, America/Los_Angeles)" unless ActiveSupport::TimeZone[time_zone]
    raise_validation_error "oauth_registration must be one of: #{OAUTH_REGISTRATIONS.join(", ")}" unless OAUTH_REGISTRATIONS.include?(oauth_registration)
    raise_validation_error "oauth_registration_domains must not be empty" if oauth_registration == "domains" && oauth_registration_domains.empty?
  end

  def ssl? = port == 443

  def url_options = {host:, port:, protocol: ssl? ? "https" : "http"}

  def asset_host = super || origin(host)

  def canonical_host = super || host

  def canonical_url(path) = "#{origin(canonical_host)}#{path}"

  private

  def origin(host_name)
    proto = ssl? ? "https://" : "http://"
    port_addr = ":#{port}" unless port == 443 || port == 80

    "#{proto}#{host_name}#{port_addr}"
  end
end
