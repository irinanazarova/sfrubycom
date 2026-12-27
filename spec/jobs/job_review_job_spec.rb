require "rails_helper"

describe JobReviewJob do
  let_it_be(:job) { create(:job, :proposed_by_scan) }

  around { |example| JobBoardConfig.with(review: true, review_daily_limit: 2, &example) }

  describe ".enqueue_daily_batch" do
    it "enqueues the oldest jobs that wait for a review, up to the daily limit" do
      second, _third = create_pair(:job, :proposed_by_scan)

      described_class.enqueue_daily_batch

      expect(described_class).to have_been_enqueued.exactly(:twice)
      expect(described_class).to have_been_enqueued.with(job)
      expect(described_class).to have_been_enqueued.with(second)
    end

    it "counts the reviews of the day, so a second scan does not start another batch" do
      travel_to Time.zone.local(2026, 12, 21, 18)
      create(:job, :proposed_by_scan, review_attempted_at: 2.hours.ago)
      create(:job, :archived, review_attempted_at: 2.hours.ago)
      create(:job, :proposed_by_scan, review_attempted_at: 1.day.ago)

      expect { described_class.enqueue_daily_batch }.not_to have_enqueued_job(described_class)
    end

    it "enqueues nothing while the review is off" do
      JobBoardConfig.with(review: false) do
        expect { described_class.enqueue_daily_batch }.not_to have_enqueued_job(described_class)
      end
    end
  end

  it "runs one review of a company at a time, so that two reviews do not search for its funding stage" do
    colleague = create(:job, :proposed_by_scan, company: job.company)
    stranger = create(:job, :proposed_by_scan)

    expect(described_class.new(colleague).concurrency_key).to eq(described_class.new(job).concurrency_key)
    expect(described_class.new(stranger).concurrency_key).not_to eq(described_class.new(job).concurrency_key)
  end

  describe "#perform" do
    before { allow(JobReviewAgent).to receive(:review!) }

    it "reviews the job and records the attempt" do
      freeze_time

      described_class.perform_now(job)

      expect(JobReviewAgent).to have_received(:review!).with(job)
      expect(job.reload.review_attempted_at).to eq(Time.current)
    end

    it "logs the suggestion" do
      allow(JobReviewAgent).to receive(:review!) { it.update!(suggested_decision: "approve", suggested_reason: "Rails, San Francisco") }

      described_class.perform_now(job)

      expect(BotRun.sole.comment).to eq("#{job.company.name}: #{job.title}. Suggests to approve: Rails, San Francisco")
    end

    it "logs that an organizer decided during the review" do
      allow(JobReviewAgent).to receive(:review!) { it.archive!(reason: "Reposted") }

      described_class.perform_now(job)

      expect(BotRun.sole.comment).to include("an organizer decided meanwhile")
    end

    it "logs that a review ended with no suggestion" do
      described_class.perform_now(job)

      expect(BotRun.sole.comment).to include("No suggestion")
    end

    it "skips a job that an organizer decided meanwhile" do
      job.archive!(reason: "Reposted")

      described_class.perform_now(job)

      expect(JobReviewAgent).not_to have_received(:review!)
    end

    it "skips every job once the review is off" do
      JobBoardConfig.with(review: false) { described_class.perform_now(job) }

      expect(JobReviewAgent).not_to have_received(:review!)
    end

    it "tries again when the API is busy" do
      allow(JobReviewAgent).to receive(:review!).and_raise(RubyLLM::RateLimitError.new("Rate limit"))

      expect { described_class.perform_now(job) }.to have_enqueued_job(described_class).with(job)
    end

    it "fails on an answer it cannot use, so that the failure shows in the jobs dashboard" do
      allow(JobReviewAgent).to receive(:review!).and_raise(JobReviewAgent::UnusableAnswer.new("Not JSON"))

      expect { described_class.perform_now(job) }.to raise_error(JobReviewAgent::UnusableAnswer)
      expect(BotRun.sole).to have_attributes(status: "failed", comment: "#{job.company.name}: #{job.title}", error: "JobReviewAgent::UnusableAnswer: Not JSON")
    end
  end
end
