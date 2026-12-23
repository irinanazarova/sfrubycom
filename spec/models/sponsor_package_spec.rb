require "rails_helper"

describe SponsorPackage do
  describe "validations" do
    it "accepts a package with no list price, and treats a blank payment link as none" do
      expect(build(:sponsor_package, price_usd: nil, payment_url: " ")).to be_valid
    end

    it "takes benefits only as a list of text" do
      expect(build(:sponsor_package, benefits: "Up to 5 conference tickets")).not_to be_valid
      expect(build(:sponsor_package, benefits: [{"text" => "Up to 5 conference tickets"}])).not_to be_valid
    end

    it "claims no more slots than the package has" do
      expect(build(:sponsor_package, slots: 5, slots_claimed: 6)).not_to be_valid
      expect(build(:sponsor_package, slots: nil, slots_claimed: 6)).to be_valid
      expect(build(:sponsor_package, slots: nil, slots_claimed: -1)).not_to be_valid
    end

    it "takes only an https payment link" do
      expect(build(:sponsor_package, payment_url: "http://buy.stripe.com/x")).not_to be_valid
    end
  end

  describe "#sold_out?" do
    it "is sold out once every slot is claimed" do
      expect(build(:sponsor_package, slots: 1, slots_claimed: 1)).to be_sold_out
      expect(build(:sponsor_package, slots: 5, slots_claimed: 3)).not_to be_sold_out
      expect(build(:sponsor_package, slots: nil, slots_claimed: 3)).not_to be_sold_out
    end
  end

  describe "#available?" do
    it "is available while on sale with a slot left" do
      expect(build(:sponsor_package, slots: 5, slots_claimed: 3)).to be_available
      expect(build(:sponsor_package, slots: 5, slots_claimed: 5)).not_to be_available
      expect(build(:sponsor_package, on_sale: false)).not_to be_available
    end

    it "is available until the last day of the conference in its time zone" do
      package = build(:sponsor_package, conference: build(:conference, starts_on: Date.new(2026, 11, 10), ends_on: Date.new(2026, 11, 12), time_zone: "America/Los_Angeles"))

      travel_to(Time.utc(2026, 11, 13, 7)) { expect(package).to be_available }
      travel_to(Time.utc(2026, 11, 13, 9)) { expect(package).not_to be_available }
    end
  end

  describe "#offers_bank_transfer?" do
    let(:package) { build(:sponsor_package, price_usd: 10_000, payment_url: "https://buy.stripe.com/ruby") }

    it "offers a bank transfer from $10,000 while the package can be paid online" do
      expect(package).to be_offers_bank_transfer
      expect(package.tap { it.price_usd = 9_999 }).not_to be_offers_bank_transfer
      expect(package.tap { it.price_usd = nil }).not_to be_offers_bank_transfer
      expect(package.tap { it.assign_attributes(price_usd: 10_000, payment_url: nil) }).not_to be_offers_bank_transfer
      expect(package.tap { it.assign_attributes(payment_url: "https://buy.stripe.com/ruby", on_sale: false) }).not_to be_offers_bank_transfer
    end
  end
end
