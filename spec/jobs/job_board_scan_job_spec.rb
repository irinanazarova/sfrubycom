require "rails_helper"

describe JobBoardScanJob do
  let(:scan) { instance_double(Job::BoardScan, call: Job::BoardScan::Result.new(proposed: [], gone: [], failed_boards: [])) }

  before { allow(Job::BoardScan).to receive(:new).and_return(scan) }

  describe "#perform" do
    it "scans the boards when the scan is on" do
      JobBoardConfig.with(scan: true) { described_class.perform_now }

      expect(scan).to have_received(:call)
    end

    it "does nothing while the scan is off" do
      described_class.perform_now

      expect(scan).not_to have_received(:call)
    end
  end
end
