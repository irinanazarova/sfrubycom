require "rails_helper"

describe PostEmailJob do
  describe "#perform" do
    it "writes to each subscriber, with a link to stop" do
      post = create(:post, title: "Out now")
      subscriptions = create_list(:blog_subscription, 2)

      perform_enqueued_jobs { described_class.perform_now(post) }

      emails = ActionMailer::Base.deliveries.last(2)
      expect(emails.flat_map(&:to)).to match_array(subscriptions.map(&:email))
      expect(emails.map(&:subject)).to all(eq("Out now"))
      expect(emails.map { it["List-Unsubscribe"].value }).to all(include("/unsubscription"))
    end
  end
end
