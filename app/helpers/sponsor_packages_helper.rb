module SponsorPackagesHelper
  def sponsor_package_price(package) = "#{short_sponsor_package_price(package)}#{" USD" if package.price_usd}"

  def short_sponsor_package_price(package)
    return package.price_label || "custom quote" unless package.price_usd

    number_to_currency(package.price_usd, precision: 0)
  end
end
