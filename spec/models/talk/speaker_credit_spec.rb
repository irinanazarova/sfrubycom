require "rails_helper"

describe Talk::SpeakerCredit do
  describe ".parse_list" do
    it "reads names with and without a company" do
      credits = described_class.parse_list("Irina Nazarova (Evil Martians), Brian Colfer and Vladimir (Vova) Dementyev (Evil Martians)")

      expect(credits.map(&:to_h)).to eq([
        {name: "Irina Nazarova", company_name: "Evil Martians"},
        {name: "Brian Colfer", company_name: nil},
        {name: "Vladimir (Vova) Dementyev", company_name: "Evil Martians"}
      ])
    end

    it "keeps commas and parentheses of a company, and names each speaker once" do
      expect(described_class.parse_list("Ada Lovelace (Engines, Inc. (US)), ada lovelace").map(&:to_s)).to eq(["Ada Lovelace (Engines, Inc. (US))"])
      expect(described_class.parse_list(nil)).to eq([])
    end
  end
end
