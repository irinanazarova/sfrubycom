require "rails_helper"

describe RubyToolsHelper do
  describe "#ruby_tool_link" do
    it "links a tool by its name, or by other text" do
      expect(helper.ruby_tool_link("Sorbet")).to eq(link: "Sorbet", href: "https://sorbet.org")
      expect(helper.ruby_tool_link("packs tools", "packs")).to eq(link: "packs", href: "https://github.com/rubyatscale")
    end

    it "raises for a tool without a URL, so a typo fails the page" do
      expect { helper.ruby_tool_link("Sorbett") }.to raise_error(KeyError)
    end
  end

  describe "#ruby_tool_markdown" do
    specify { expect(helper.ruby_tool_markdown("Puma")).to eq("[Puma](https://puma.io)") }
  end
end
