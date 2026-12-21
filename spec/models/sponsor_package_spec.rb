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

    it "takes only an https payment link" do
      expect(build(:sponsor_package, payment_url: "http://buy.stripe.com/x")).not_to be_valid
    end
  end
end
