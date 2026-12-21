require "rails_helper"

describe NewJobsNotifier do
  subject(:notifier) { described_class.new(jobs) }

  let_it_be(:company) { create(:company, name: "Acme & Co") }
  let(:jobs) { [create(:job, company:, slug: "staff-acme", title: "Staff Engineer | Rails", location: "Remote (US)", salary: "$200K - $250K")] }

  around { |example| SlackConfig.with(jobs_webhook_url: "https://hooks.example.com/services/T0/B0/x", &example) }

  describe "#message" do
    it "links one job to its card, with the location and a salary that has a figure" do
      expect(notifier.message).to eq(<<~TEXT.chomp)
        New on the SF Ruby jobs board:
        • *Acme &amp; Co*: <http://localhost:3000/jobs#staff-acme|Staff Engineer / Rails>
           Remote (US) · $200K - $250K
      TEXT
    end

    context "with an entry-level job" do
      let(:jobs) do
        [create(:job, company:, slug: "senior-acme", title: "Senior Engineer", salary: "Not disclosed"),
          create(:job, company:, slug: "new-grad-acme", title: "Software Engineer, New Grad", salary: nil)]
      end

      it "lists the entry-level job first and links the entry-level filter" do
        expect(notifier.message).to eq(<<~TEXT.chomp)
          2 new on the SF Ruby jobs board:
          • *Acme &amp; Co*: <http://localhost:3000/jobs#new-grad-acme|Software Engineer, New Grad> · *Entry level*
             Remote (US)
          • *Acme &amp; Co*: <http://localhost:3000/jobs#senior-acme|Senior Engineer>
             Remote (US)
          All entry-level roles: <http://localhost:3000/jobs?level=entry|localhost:3000/jobs?level=entry>
        TEXT
      end
    end

    context "with more jobs than a message lists" do
      let(:jobs) { create_list(:job, described_class::MAX_LISTED_JOBS + 2, company:) }

      it "points at the board for the rest" do
        expect(notifier.message.lines.count { it.start_with?("•") }).to eq(described_class::MAX_LISTED_JOBS)
        expect(notifier.message).to end_with("…and 2 more at <http://localhost:3000/jobs|localhost:3000/jobs>")
      end
    end
  end

  describe "#deliver" do
    let(:webhook) { instance_double(Slack::Webhook, post: nil) }

    before { allow(Slack::Webhook).to receive(:new).with(url: "https://hooks.example.com/services/T0/B0/x").and_return(webhook) }

    it "posts the message to the jobs channel" do
      notifier.deliver

      expect(webhook).to have_received(:post).with(notifier.message)
    end

    it "posts nothing while the webhook is not set" do
      SlackConfig.with(jobs_webhook_url: nil) { notifier.deliver }

      expect(webhook).not_to have_received(:post)
    end
  end

  describe ".deliver_later" do
    it "enqueues the post of the jobs" do
      expect { described_class.deliver_later(jobs) }.to have_enqueued_job(NewJobsSlackJob).with(jobs.map(&:id))
    end

    it "enqueues nothing while the webhook is not set" do
      SlackConfig.with(jobs_webhook_url: nil) do
        expect { described_class.deliver_later(jobs) }.not_to have_enqueued_job(NewJobsSlackJob)
      end
    end
  end
end
