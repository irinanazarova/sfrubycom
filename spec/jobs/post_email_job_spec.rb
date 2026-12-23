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
      expect(emails.map { it["List-Unsubscribe-Post"].value }).to all(eq("List-Unsubscribe=One-Click"))
    end

    it "writes once when an organizer clicked twice" do
      post = create(:post)
      create(:blog_subscription)

      expect { 2.times { described_class.perform_now(post) } }.to have_enqueued_job(MailDeliveryJob).once
      expect(post.reload.emailed_at).to be_present
    end

    it "lets sign-in links go first" do
      create(:blog_subscription)

      expect { described_class.perform_now(create(:post)) }.to have_enqueued_job(MailDeliveryJob).at_priority(described_class::PRIORITY_AFTER_SIGN_IN_LINKS)
    end

    it "writes to nobody once the post is a draft again" do
      post = create(:post)
      create(:blog_subscription)
      described_class.perform_now(post)
      post.unpublish

      expect { perform_enqueued_jobs }.not_to change(ActionMailer::Base.deliveries, :count)
    end
  end
end
