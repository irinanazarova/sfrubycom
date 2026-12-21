module SponsorPackagesHelper
  def sponsor_package_price(package) = package.price_usd ? "#{number_to_currency(package.price_usd, precision: 0)} USD" : "custom quote"
end
