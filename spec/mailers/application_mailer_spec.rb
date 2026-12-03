require "rails_helper"

describe ApplicationMailer do
  describe "#check" do
    let(:mail) { described_class.check("test@example.com", "Hello") }
    let(:brand_color) { Rails.root.join("app/views/mailers/email.css").read[/^\.brand \{\n  color: (#\h{6});/, 1] }

    specify "inlines email.css into style attributes" do
      mail.deliver_now

      html = ActionMailer::Base.deliveries.last.html_part.body.decoded
      page = Nokogiri::HTML(html)

      expect(brand_color).to be_present
      expect(page.at_css("a[href]")["style"]).to include("background-color: #{brand_color}")
      expect(page.at_css("p")["style"]).to include("color: #{brand_color}")
      expect(page.css("[class]")).to be_empty
    end

    specify "uses the sender from MailerConfig" do
      expect(mail.from).to eq([MailerConfig.from])
    end
  end
end
