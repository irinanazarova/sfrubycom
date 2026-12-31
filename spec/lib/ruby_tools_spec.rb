require "rails_helper"

describe RubyTools do
  describe ".url" do
    specify { expect(described_class.url("Sorbet")).to eq("https://sorbet.org") }

    it "raises for a tool without a URL, so a typo fails the page" do
      expect { described_class.url("Sorbett") }.to raise_error(KeyError)
    end
  end

  describe ".urls" do
    specify "every tool URL is https" do
      expect(described_class.urls.values).to all(start_with("https://"))
    end
  end
end
