require "rails_helper"

describe Job::LinkCheck do
  let(:at) { Time.zone.local(2026, 12, 23, 6, 23) }
  let(:statuses) { {"https://acme.example.com/jobs/1" => :closed} }
  let(:link_check) { described_class.new(at:, read_link: ->(url) { statuses.fetch(url) }) }

  let_it_be(:job) { create(:job, url: "https://acme.example.com/jobs/1") }

  describe "#call" do
    it "takes a job off the list when its link is closed, and puts it back when the link opens" do
      expect(link_check.call).to contain_exactly(job)
      expect(Job.listed).to be_empty

      statuses[job.url] = :open

      expect(link_check.call).to be_empty
      expect(Job.listed).to contain_exactly(job)
    end

    it "changes nothing when the site does not say" do
      job.update!(gone_from_board_at: at)
      statuses[job.url] = :unknown

      expect { link_check.call }.not_to change { job.reload.gone_from_board_at }
    end

    it "leaves a job on a board that the scan reads to the scan" do
      create(:job, url: "https://job-boards.greenhouse.io/gusto/jobs/100")

      expect(link_check.call).to contain_exactly(job)
    end

    it "goes on to the next job when one link cannot be checked" do
      create(:job, url: "https://broken.example.com/jobs/2")

      expect(link_check.call).to contain_exactly(job)
    end
  end
end
