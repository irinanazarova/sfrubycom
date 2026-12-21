require "rails_helper"

describe Slack::Mrkdwn do
  describe ".link" do
    it "escapes the text, keeps a pipe from ending it, and shows a URL without its scheme" do
      expect(described_class.link("https://sfruby.com/jobs#a", "R&D | <Rails>")).to eq("<https://sfruby.com/jobs#a|R&amp;D / &lt;Rails&gt;>")
      expect(described_class.link("https://sfruby.com/jobs")).to eq("<https://sfruby.com/jobs|sfruby.com/jobs>")
    end
  end
end
