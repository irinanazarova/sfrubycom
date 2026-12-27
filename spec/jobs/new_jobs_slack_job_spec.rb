require "rails_helper"

describe NewJobsSlackJob do
  describe "#perform" do
    let(:webhook) { instance_double(Slack::Webhook, post: nil) }

    around { |example| SlackConfig.with(jobs_webhook_url: "https://hooks.example.com/services/T0/B0/x", &example) }

    before { allow(Slack::Webhook).to receive(:new).and_return(webhook) }

    it "posts the jobs that are still live" do
      live = create(:job, title: "Rails Engineer")
      archived = create(:job, :archived, title: "Closed Role")

      described_class.perform_now([live.id, archived.id])

      expect(webhook).to have_received(:post) do |text|
        expect(text).to include("Rails Engineer")
        expect(text).not_to include("Closed Role")
      end
      expect(BotRun.sole.comment).to eq("Announced: #{live.company.name}: Rails Engineer")
    end

    it "tries again when Slack refuses the post" do
      allow(webhook).to receive(:post).and_raise(Slack::Webhook::Error)

      expect { described_class.perform_now([create(:job).id]) }.to have_enqueued_job(described_class)
      expect(BotRun.sole).to be_failed
    end

    it "logs that it posted nothing when the webhook is gone" do
      SlackConfig.with(jobs_webhook_url: nil) { described_class.perform_now([create(:job).id]) }

      expect(webhook).not_to have_received(:post)
      expect(BotRun.sole.comment).to eq("Nothing posted: the Slack webhook is not set")
    end

    it "posts nothing when no job is live anymore" do
      described_class.perform_now([create(:job, :archived).id])

      expect(webhook).not_to have_received(:post)
      expect(BotRun.sole.comment).to start_with("Nothing posted")
    end
  end
end
