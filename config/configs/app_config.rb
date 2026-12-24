class AppConfig < ApplicationConfig
  REGISTRATIONS = %w[open domains closed].freeze

  attr_config :host, :port, :asset_host, :canonical_host, :plausible_domain,
    app_name: "SF Ruby",
    time_zone: "America/Los_Angeles",
    registration: "closed",
    registration_domains: [],
    proxy_ips: [],
    magic_link_ttl_minutes: 60,
    invitation_ttl_days: 7

  coerce_types port: :integer,
    registration_domains: {type: :string, array: true},
    proxy_ips: {type: :string, array: true},
    magic_link_ttl_minutes: :integer, invitation_ttl_days: :integer

  on_load do
    raise_validation_error "time_zone must be a time zone name (for example, America/Los_Angeles)" unless ActiveSupport::TimeZone[time_zone]
    raise_validation_error "registration must be one of: #{REGISTRATIONS.join(", ")}" unless REGISTRATIONS.include?(registration)
    raise_validation_error "registration_domains must not be empty" if registration == "domains" && registration_domains.empty?
    raise_validation_error "proxy_ips must be IP addresses" unless proxy_ips.all? { Resolv::AddressRegex.match?(it) }
  end

  def ssl? = port == 443

  def url_options = {host:, port:, protocol: ssl? ? "https" : "http"}

  def asset_host = super || origin(host)

  def canonical_host = super || host

  def canonical_url(path) = "#{origin(canonical_host)}#{path}"

  def registration_open_for?(email)
    case registration
    when "open" then true
    when "domains" then registration_domains.include?(email.to_s.split("@").last)
    else false
    end
  end

  def trusted_proxies = ActionDispatch::RemoteIp::TRUSTED_PROXIES + proxy_ips.map { IPAddr.new(it) }

  private

  def origin(host_name) = (ssl? ? URI::HTTPS : URI::HTTP).build(host: host_name, port:).to_s
end
