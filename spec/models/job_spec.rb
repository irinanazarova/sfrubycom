require "rails_helper"

describe Job do
  describe "#level" do
    it "reads the level from the title, a management title before a staff or senior one" do
      expect(build(:job, title: "Engineering Manager, Payments").level).to eq("manager")
      expect(build(:job, title: "Principal Engineer").level).to eq("staff")
      expect(build(:job, title: "Founding Engineer").level).to eq("senior")
      expect(build(:job, title: "Software Engineer").level).to eq("mid")
      expect(build(:job, title: "Software Engineer, New Grad").level).to eq("entry")
    end

    it "follows entry_level when the record sets it" do
      expect(build(:job, title: "Software Engineer", entry_level: true).level).to eq("entry")
      expect(build(:job, title: "Software Engineer Intern", entry_level: false).level).to eq("mid")
    end
  end

  describe "#work_types" do
    it "reads the arrangements from the location; a city alone means on-site, a city beside remote adds on-site" do
      expect(build(:job, location: "Remote (US)").work_types).to eq(["remote"])
      expect(build(:job, location: "San Francisco, CA").work_types).to eq(["onsite"])
      expect(build(:job, location: "San Francisco, CA (Hybrid)").work_types).to eq(["hybrid"])
      expect(build(:job, location: "Remote (US) / New York").work_types).to contain_exactly("remote", "onsite")
    end
  end

  describe "#geos" do
    it "files the Bay Area before the rest of California, a known city elsewhere under no place, and anything unknown under the Bay Area" do
      expect(build(:job, location: "Oakland, CA").geos).to eq(["sf-bay"])
      expect(build(:job, location: "Los Angeles, CA").geos).to eq(["california"])
      expect(build(:job, location: "Remote (US) or San Diego").geos).to eq(["california", "remote-us"])
      expect(build(:job, location: "New York, NY").geos).to eq([])
      expect(build(:job, location: "Somewhere").geos).to eq(["sf-bay"])
    end
  end

  describe "#salary_ceiling_usd" do
    it "reads the highest amount, a bare amount under $1,000 in thousands, with no ceiling for an open-ended salary" do
      expect(build(:job, salary: "$183K - $283.5K").salary_ceiling_usd).to eq(283_500)
      expect(build(:job, salary: "$200000 - $240000").salary_ceiling_usd).to eq(240_000)
      expect(build(:job, salary: "$1.2M").salary_ceiling_usd).to eq(1_200_000)
      expect(build(:job, salary: "$150 - $200").salary_ceiling_usd).to eq(200_000)
      expect(build(:job, salary: "$200K+ base + equity").salary_ceiling_usd).to eq(Float::INFINITY)
      expect(build(:job, salary: "Not disclosed").salary_ceiling_usd).to be_nil
    end
  end

  describe "#chips" do
    it "takes only the chips of the vocabulary, and lists them focus first, then stack, then signal" do
      expect(build(:job, chips: ["Backend", "Rust"])).not_to be_valid
      expect(build(:job, chips: ["Mentorship", "Hotwire", "Backend"]).ordered_chips).to eq(["Backend", "Hotwire", "Mentorship"])
    end
  end

  describe ".of_posting" do
    let_it_be(:job) { create(:job, url: "https://www.example.com/careers/?gh_jid=1&utm_source=x") }

    it "reads past the tracking and keeps the id of the posting" do
      expect(described_class.of_posting("http://example.com/careers?ref=a&gh_jid=1")).to contain_exactly(job)
      expect(described_class.of_posting("https://example.com/careers?gh_jid=2")).to be_empty
    end

    it "knows a posting of a board under each of its addresses" do
      scanned = create(:job, url: "https://example.com/roles/rails", board_posting_id: "4012345")
      expect(described_class.of_posting("https://boards.greenhouse.io/acme/jobs/4012345")).to contain_exactly(scanned)
      expect(described_class.of_posting("https://job-boards.greenhouse.io/acme/jobs/1")).to contain_exactly(job)
    end

    it "keeps two postings of one page apart by the fragment" do
      create(:job, url: "https://example.org/careers?utm_source=x#job-1")
      expect(described_class.of_posting("https://example.org/careers?utm_source=x#job-2")).to be_empty
    end
  end

  describe "#valid?" do
    it "asks a live job for the details its card shows, a job under review for a company and a title, and an archived job only for its posting" do
      expect(build(:job, description: nil)).not_to be_valid
      expect(build(:job, :pending_review, description: nil, location: nil, employment_type: nil, posted_on: nil)).to be_valid
      expect(build(:job, :pending_review, company: nil)).not_to be_valid
      expect(build(:job, :archived, company: nil, title: nil, description: nil, posted_on: nil)).to be_valid
    end
  end

  describe "#approve!" do
    it "puts the job on the board, dated today unless it has a date, and forgets why it waited" do
      travel_to Time.zone.local(2026, 12, 21, 10)
      job = create(:job, :held, posted_on: nil)

      job.approve!

      expect(job.reload).to have_attributes(status: "live", posted_on: Date.new(2026, 12, 21), hold_reason: nil)
    end

    it "refuses a job without the details of a card" do
      job = create(:job, :pending_review, description: nil)

      expect { job.approve! }.to raise_error(ActiveRecord::RecordInvalid)
      expect(job.reload).to be_pending_review
    end
  end

  describe "#archive!" do
    it "takes the job off the board with the reason and the live job that replaces it" do
      replacement = create(:job)
      job = create(:job)

      job.archive!(reason: "Reposted under a new id", replaced_by: replacement, at: Time.zone.local(2026, 12, 21))

      expect(job.reload).to have_attributes(status: "archived", archive_reason: "Reposted under a new id", replaced_by: replacement,
        archived_at: Time.zone.local(2026, 12, 21))
    end

    it "takes only a live job as the replacement" do
      expect { create(:job).archive!(reason: "Closed", replaced_by: create(:job, :archived)) }.to raise_error(ActiveRecord::RecordInvalid)
    end

    it "keeps saving an archived job after its replacement leaves the board" do
      replacement = create(:job)
      job = create(:job)
      job.archive!(reason: "Reposted", replaced_by: replacement)
      replacement.archive!(reason: "Closed")

      expect(job.reload.update(archive_reason: "Reposted under a new id")).to be(true)
    end

    it "asks for the reason" do
      job = create(:job)

      expect(job.archive(reason: "")).to be(false)
      expect(job.reload).to be_live
    end
  end

  describe "#hold!" do
    it "keeps the reason and forgets the archive details" do
      job = create(:job, :archived)

      job.hold!(reason: "Series D")

      expect(job.reload).to have_attributes(status: "held", hold_reason: "Series D", archived_at: nil, archive_reason: nil)
    end
  end
end
