require "rails_helper"

describe JobBoardScanJob do
  let(:scan) { instance_double(Job::BoardScan, call: Job::BoardScan::Result.new(proposed: [], gone: [], failed_boards: [])) }

  let(:link_check) { instance_double(Job::LinkCheck, call: []) }

  before do
    allow(Job::BoardScan).to receive(:new).and_return(scan)
    allow(Job::LinkCheck).to receive(:new).and_return(link_check)
  end

  describe "#perform" do
    it "scans the boards and checks the other links when the scan is on" do
      JobBoardConfig.with(scan: true) { described_class.perform_now }

      expect(scan).to have_received(:call)
      expect(link_check).to have_received(:call)
    end

    it "enqueues the reviews of the proposed jobs after the scan" do
      job = create(:job, :proposed_by_scan)

      JobBoardConfig.with(scan: true, review: true) do
        expect { described_class.perform_now }.to have_enqueued_job(JobReviewJob).with(job)
      end
    end

    it "does nothing while the scan is off" do
      described_class.perform_now

      expect(scan).not_to have_received(:call)
    end
  end
end
