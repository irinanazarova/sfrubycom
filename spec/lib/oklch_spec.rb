require "rails_helper"

describe Oklch do
  describe ".from_hex" do
    it "converts sRGB to OKLCH with the matrices of https://bottosson.github.io/posts/oklab/" do
      expect(described_class.from_hex("#ff5545")).to eq("oklch(68% 0.2086 29.03)")
    end

    it "gives grays a zero hue" do
      expect(described_class.from_hex("#ffffff")).to eq("oklch(100% 0 0)")
      expect(described_class.from_hex("#000000")).to eq("oklch(0% 0 0)")
    end
  end
end
