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
end
