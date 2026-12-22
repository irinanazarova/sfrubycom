require "rails_helper"

describe SponsorPackagesHelper do
  describe "#sponsor_package_price" do
    it "is the price in dollars, else the label of the package, else a custom quote" do
      expect(helper.sponsor_package_price(build(:sponsor_package, price_usd: 20_000))).to eq("$20,000 USD")
      expect(helper.sponsor_package_price(build(:sponsor_package, price_usd: nil, price_label: "With Ruby or Pickaxe"))).to eq("With Ruby or Pickaxe")
      expect(helper.sponsor_package_price(build(:sponsor_package, price_usd: nil, price_label: nil))).to eq("custom quote")
    end
  end
end
