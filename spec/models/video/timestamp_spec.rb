require "rails_helper"

describe Video::Timestamp do
  it "reads and writes the times of a YouTube description" do
    {"0:00" => 0, "6:49" => 409, "1:02:33" => 3753}.each do |text, second|
      expect(described_class.parse(text)).to eq(second)
      expect(described_class.format(second)).to eq(text)
    end
    expect(described_class.parse("01:18:16")).to eq(4696)
  end

  it "has no second for a text that is not a time" do
    expect(["", nil, "6:75", "soon"].map { described_class.parse(it) }).to all(be_nil)
    expect(described_class.format(nil)).to be_nil
  end
end
