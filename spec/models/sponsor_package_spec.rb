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
  end
end
