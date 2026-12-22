require "rails_helper"

describe CompaniesHelper do
  describe "#logo_card_size" do
    let(:company) { build(:company, :with_logo) }

    it "gives the size of the card variant: the logo scaled down to fit 480x224, keeping its proportions" do
      company.logo.blob.metadata.merge!(width: 1502, height: 447)

      expect(helper.logo_card_size(company)).to eq(width: 480, height: 143)
    end

    it "keeps a logo that fits as it is" do
      company.logo.blob.metadata.merge!(width: 200, height: 100)

      expect(helper.logo_card_size(company)).to eq(width: 200, height: 100)
    end

    it "gives no size before the logo is analyzed" do
      expect(helper.logo_card_size(company)).to eq({})
    end
  end
end
