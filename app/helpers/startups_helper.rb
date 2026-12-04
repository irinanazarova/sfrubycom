module StartupsHelper
  SHORT_USD_UNITS = {million: "M", billion: "B"}.freeze

  def short_usd(amount)
    number_to_human(amount, units: SHORT_USD_UNITS, format: "$%n%u", precision: 4, significant: true)
  end

  def display_host(url) = URI(url).then { "#{it.host.delete_prefix("www.")}#{it.path.delete_suffix("/")}" }
end
