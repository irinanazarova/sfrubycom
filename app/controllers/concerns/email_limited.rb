module EmailLimited
  extend ActiveSupport::Concern

  MAX_PER_HOUR = 600
  MAX_PER_VISITOR_PER_HOUR = 60
  MAX_PER_ADDRESS_PER_HOUR = 5
  IPV6_NETWORK_BITS = 64

  class_methods do
    def limit_emails(to:, with:, **options)
      shared = {within: 1.hour, scope: "emails", with:, **options}

      rate_limit(to: MAX_PER_VISITOR_PER_HOUR, name: "visitor", by: -> { visitor_network }, **shared)
      rate_limit(to: MAX_PER_ADDRESS_PER_HOUR, name: "address", by: -> { mailbox_of(instance_exec(&to)) }, **shared)
      rate_limit(to: MAX_PER_HOUR, name: "site", by: -> {}, **shared, with: -> {
        report_full_hour
        instance_exec(&with)
      })
    end
  end

  private

  def report_full_hour
    first_refusal = Rails.cache.write("emails/full_hour_reported", true, unless_exist: true, expires_in: 1.hour)
    Rails.error.report(StandardError.new("People asked for more than #{MAX_PER_HOUR} emails in an hour"), handled: true) if first_refusal
  end

  def visitor_network
    address = IPAddr.new(request.remote_ip)
    address.ipv6? ? address.mask(IPV6_NETWORK_BITS).to_s : address.to_s
  end

  def mailbox_of(email) = User.normalize_value_for(:email, email.to_s).sub(/\+[^@]*(?=@)/, "")
end
