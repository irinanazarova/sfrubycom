require "rails_helper"

describe Person::SocialLink do
  describe ".parse" do
    it "splits the links a speaker typed in one field, adds the scheme and drops the duplicates" do
      links = described_class.parse(["x.com/ada, https://www.linkedin.com/in/ada; https://x.com/ada/", "paolino.me."])

      expect(links.map { [it.platform, it.url, it.host] }).to eq([
        ["x", "https://x.com/ada", "x.com"],
        ["linkedin", "https://www.linkedin.com/in/ada", "linkedin.com"],
        [nil, "https://paolino.me", "paolino.me"]
      ])
    end

    it "knows twitter.com as X and skips text that is no link" do
      expect(described_class.parse(["https://twitter.com/ada", "http://"]).map(&:platform)).to eq(["x"])
    end
  end
end
