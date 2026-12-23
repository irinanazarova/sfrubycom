require "rails_helper"

describe Job::Board do
  subject(:board) { described_class.new(Job.newest_first, filters:) }

  let(:filters) { {} }

  let_it_be(:fintech) { create(:company, industry: "Fintech", growth_stage: "growth") }
  let_it_be(:saas) { create(:company, industry: "Enterprise SaaS", growth_stage: "seed") }
  let_it_be(:sponsor) { create(:company).tap { create(:sponsorship, company: it) } }
  let_it_be(:remote) { create(:job, company: fintech, location: "Remote (US)", salary: "$120K - $160K", posted_on: Date.new(2026, 11, 20)) }
  let_it_be(:onsite) { create(:job, company: saas, location: "San Francisco, CA", salary: "$190K - $230K", posted_on: Date.new(2026, 11, 10)) }
  let_it_be(:entry) { create(:job, company: fintech, title: "Software Engineer, New Grad", location: "Oakland, CA", posted_on: Date.new(2026, 10, 1)) }
  let_it_be(:featured) { create(:job, company: saas, featured: true, posted_on: Date.new(2026, 8, 1)) }
  let_it_be(:sponsored) { create(:job, company: sponsor, title: "Senior Hotwire Engineer", chips: ["Hotwire"], posted_on: Date.new(2026, 9, 1)) }

  describe "#jobs" do
    it "puts the job board sponsors first, then the entry-level roles, then the featured ones, then the newest" do
      expect(board.jobs).to eq([sponsored, entry, featured, remote, onsite])
      expect(board.promoted?(sponsored)).to be(true)
    end

    it "puts the jobs of a recent meetup host among the sponsors' jobs" do
      create(:event, host_company: saas, starts_at: 1.month.ago)

      expect(board.jobs).to eq([onsite, sponsored, featured, entry, remote])
      expect(board.promoted?(onsite)).to be(true)
    end
  end

  describe "#results" do
    it "keeps a job that has any value of a facet and every facet" do
      filters.merge!("worktype" => "remote,onsite", "industry" => "fintech")

      expect(board.results).to eq([entry, remote])
    end

    it "keeps a job that pays at least the minimum salary, in thousands of dollars" do
      filters["salary"] = "180"

      expect(board.results).to eq([sponsored, entry, featured, onsite])
    end

    it "keeps only the jobs of a company, whatever the other jobs say" do
      remote.update!(description: "Works with #{sponsor.slug}")
      filters["company"] = sponsor.slug

      expect(board.results).to eq([sponsored])
      expect(board).to be_filtered
      expect(board.params_toggling("level", "senior")).to eq("level" => "senior", "company" => sponsor.slug)
      expect(board.selected_count).to eq(1)
    end

    it "keeps a job that has every search term" do
      filters["q"] = "hotwire  SENIOR"

      expect(board.results).to eq([sponsored])
    end
  end

  describe "#facets" do
    it "counts an option as the results it would give: a second value of a facet widens them" do
      filters["worktype"] = "remote"

      work = board.facets.find { it.key == "worktype" }
      expect(work.options.map { [it.value, it.count, it.selected] }).to eq([["remote", 3, true], ["onsite", 5, false]])
    end
  end

  describe "#params_toggling" do
    it "adds a value to its facet or takes it away, and keeps the search" do
      filters.merge!("worktype" => "remote", "q" => "rails")

      expect(board.params_toggling("worktype", "onsite")).to eq("worktype" => "onsite,remote", "q" => "rails")
      expect(board.params_toggling("worktype", "remote")).to eq("q" => "rails")
      expect(board.params_toggling("salary", "150")).to eq("worktype" => "remote", "salary" => "150", "q" => "rails")
    end
  end
end
