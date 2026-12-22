require "rails_helper"

describe Job::BoardScan do
  subject(:scan) { described_class.new(at:, read_board:) }

  let(:boards) { {"gusto" => postings} }
  let(:read_board) { ->(board) { boards.fetch(board.org) } }

  let(:at) { Time.zone.local(2026, 12, 21, 6, 23) }
  let_it_be(:gusto) { create(:company, name: "Gusto", slug: "gusto") }
  let(:rails_role) do
    JobBoards::Posting.new(id: "700", title: "Senior Rails Engineer", url: "https://job-boards.greenhouse.io/gusto/jobs/700",
      location: "San Francisco, CA", pay: "$200K - $250K", published_on: Date.new(2026, 12, 18), text: "Rails monolith")
  end
  let(:listed_role) { rails_role.with(id: "100", title: "Staff Engineer", url: "https://job-boards.greenhouse.io/gusto/jobs/100") }
  let(:sales_role) { rails_role.with(id: "800", title: "Sales Engineer", url: "https://job-boards.greenhouse.io/gusto/jobs/800") }
  let(:postings) { [rails_role, listed_role, sales_role] }

  before do
    create(:job, company: gusto, slug: "staff-engineer-gusto", url: "https://job-boards.greenhouse.io/gusto/jobs/100")
  end

  describe "#call" do
    it "proposes the new postings that fit the board for review, once" do
      result = scan.call

      expect(result.proposed).to contain_exactly(have_attributes(
        status: "pending_review", slug: "senior-rails-engineer-gusto", company: gusto, title: "Senior Rails Engineer",
        location: "San Francisco, CA", salary: "$200K - $250K", url: rails_role.url, posted_on: Date.new(2026, 12, 18), board_posting_id: "700"
      ))
      expect(JobBoard.sole).to have_attributes(company: gusto, scanned_at: at)
      expect { described_class.new(at:, read_board:).call }.not_to change(Job, :count)
    end

    it "knows a posting from its id in a job's URL on the company's own careers page" do
      create(:job, :archived, company: gusto, url: "https://gusto.com/careers/senior-rails-engineer-700")

      expect(scan.call.proposed).to be_empty
    end

    it "does not take a posting id for part of a longer one" do
      create(:job, :archived, company: gusto, url: "https://gusto.com/careers/senior-rails-engineer-1700")

      expect(scan.call.proposed).to contain_exactly(have_attributes(board_posting_id: "700"))
    end

    it "marks a live job whose posting left its board, and clears the mark when it is back" do
      postings.delete(listed_role)

      expect(scan.call.gone).to contain_exactly(have_attributes(slug: "staff-engineer-gusto"))
      expect(Job.find_by!(slug: "staff-engineer-gusto").gone_from_board_at).to eq(at)

      postings << listed_role
      described_class.new(at:, read_board:).call

      expect(Job.find_by!(slug: "staff-engineer-gusto").gone_from_board_at).to be_nil
    end

    it "does not mark a job that links to the board and not to a posting" do
      create(:job, company: gusto, url: "https://job-boards.greenhouse.io/gusto")

      expect(scan.call.gone).to be_empty
    end

    it "records a board that does not answer and keeps its jobs" do
      boards["gusto"] = nil

      result = scan.call

      expect(result.failed_boards).to contain_exactly(have_attributes(org: "gusto", failed_at: at))
      expect(result.gone).to be_empty
    end

    it "goes on to the next board when a posting of one cannot be saved" do
      create(:job_board, kind: "ashby", org: "binti")
      boards["binti"] = [rails_role.with(id: "b-1", company_name: "Binti", url: "https://jobs.ashbyhq.com/binti/b-1")]
      boards["gusto"] = [rails_role.with(id: "701", title: "Rails Engineer", url: "https://job-boards.greenhouse.io/gusto/jobs/701"), rails_role.with(url: "not a url")]

      result = scan.call

      expect(result.failed_boards).to contain_exactly(have_attributes(org: "gusto", failed_at: at, scanned_at: nil))
      expect(result.proposed).to contain_exactly(have_attributes(board_posting_id: "b-1"))
      expect(Job.where(board_posting_id: "701")).to be_empty
    end

    it "goes on to the next board when the answer of one cannot be read" do
      create(:job_board, kind: "ashby", org: "binti")
      boards["binti"] = [rails_role.with(id: "b-1", company_name: "Binti", url: "https://jobs.ashbyhq.com/binti/b-1")]
      boards.delete("gusto")

      expect(scan.call).to have_attributes(
        failed_boards: contain_exactly(have_attributes(org: "gusto", failed_at: at)),
        proposed: contain_exactly(have_attributes(board_posting_id: "b-1"))
      )
    end

    it "takes a closed job off the list even when the job is not valid and a new posting of its board cannot be saved" do
      postings.replace([rails_role, rails_role.with(id: "701", url: "not a url")])
      Job.find_by!(slug: "staff-engineer-gusto").update_columns(description: nil)

      result = scan.call

      expect(result).to have_attributes(proposed: be_empty, gone: contain_exactly(have_attributes(slug: "staff-engineer-gusto")),
        failed_boards: contain_exactly(have_attributes(org: "gusto")))
      expect(Job.where(board_posting_id: "700")).to be_empty
      expect(Job.listed).to be_empty
    end

    it "does not leave behind the company of a board whose changes were rolled back" do
      create(:job_board, kind: "ashby", org: "binti")
      binti_role = rails_role.with(id: "b-1", company_name: "Binti", url: "https://jobs.ashbyhq.com/binti/b-1")
      boards["binti"] = [binti_role, binti_role.with(id: "b-2", url: "not a URL")]

      expect(scan.call.failed_boards).to contain_exactly(have_attributes(org: "binti"))
      expect(Company.identify("Binti")).to be_nil
    end

    it "names the company of a watched board after the posting" do
      create(:job_board, kind: "ashby", org: "binti")
      boards["binti"] = [rails_role.with(id: "b-1", company_name: "Binti", url: "https://jobs.ashbyhq.com/binti/b-1")]

      expect(scan.call.proposed).to include(have_attributes(slug: "senior-rails-engineer-binti", company: have_attributes(name: "Binti")))
    end
  end
end
