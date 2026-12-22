require "rails_helper"

describe MailLinksHelper do
  describe "#mailto_url" do
    specify { expect(helper.mailto_url("hi@sfruby.com")).to eq("mailto:hi@sfruby.com") }

    it "encodes the body and the subject for a mail app" do
      expect(helper.mailto_url("hi@sfruby.com", body: "Hi Irina", subject: "Gold & Ruby"))
        .to eq("mailto:hi@sfruby.com?body=Hi%20Irina&subject=Gold%20%26%20Ruby")
    end
  end
end
