module SponsorPackagesHelper
  def sponsor_package_price(package)
    return package.price_label || "custom quote" unless package.price_usd

    "#{number_to_currency(package.price_usd, precision: 0)} USD"
  end
end
