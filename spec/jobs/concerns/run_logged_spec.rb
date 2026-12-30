require "rails_helper"

describe RunLogged do
  let(:job_class) do
    Class.new(ApplicationJob) do
      include RunLogged

      def self.name = "JobAlertsJob"

      def perform(error = nil)
        self.run_comment = "Alerts to check: 2"
        raise ArgumentError, error if error
      end
    end
  end

  let(:run) { BotRun.sole }

  it "records a run with its comment" do
    freeze_time

    job_class.perform_now

    expect(run).to have_attributes(bot: "job_alerts", status: "succeeded", comment: "Alerts to check: 2", error: nil, finished_at: Time.current)
  end

  it "records the error of a failed run and lets the job fail" do
    expect { job_class.perform_now("No such alert") }.to raise_error(ArgumentError)

    expect(run).to have_attributes(status: "failed", comment: "Alerts to check: 2", error: "ArgumentError: No such alert")
    expect(run.finished_at).to be_present
  end

  it "shows a run as running until it ends" do
    statuses = []
    job_class.define_method(:perform) { statuses << BotRun.sole.status }

    job_class.perform_now

    expect(statuses).to eq(["running"])
  end

  it "does the work when the log cannot be written" do
    allow(BotRun).to receive(:create!).and_raise(ActiveRecord::StatementTimeout)

    expect { job_class.perform_now }.not_to raise_error
    expect(BotRun.count).to eq(0)
  end

  it "has a bot for every job that keeps a log" do
    Rails.autoloaders.main.eager_load_dir(Rails.root.join("app/jobs").to_s)
    bots = ApplicationJob.descendants.select { it.include?(described_class) && Object.const_defined?(it.name) && it.name.constantize == it }.map { it.name.underscore.delete_suffix("_job") }

    expect(bots).to match_array(BotRun::BOTS)
  end
end
