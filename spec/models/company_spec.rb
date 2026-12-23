require "rails_helper"

describe Company do
  it "turns capitals and underscores into a slug" do
    expect(build(:company, slug: " Bolt_New ").slug).to eq("bolt-new")
  end

  it "takes only a URL that the pages can read" do
    expect(build(:company, url: "https://example.com/über")).not_to be_valid
    expect(build(:company, url: "https://example.com/%C3%BCber")).to be_valid
  end

  it "leaves its news when it is deleted" do
    news_item = create(:news_item, company: create(:company))

    expect { news_item.company.destroy! }.to change { news_item.reload.company }.to(nil)
  end

  it "is a unicorn from a $1B valuation" do
    expect(build(:company, valuation_usd: 999_000_000)).not_to be_unicorn
    expect(build(:company, valuation_usd: 1_000_000_000)).to be_unicorn
    expect(build(:company, valuation_usd: nil)).not_to be_unicorn
  end

  it "lists the startups with a demo first, the rest in the order they were added" do
    first = create(:company, :startup)
    with_demo = create(:company, :startup, :with_demo_video)
    last = create(:company, :startup)
    create(:company)

    expect(Company.ruby_products.demos_first).to eq([with_demo, first, last])
  end

  it "takes a logo only in a format it can resize" do
    company = build(:company)
    company.logo.attach(io: StringIO.new("<svg xmlns='http://www.w3.org/2000/svg'/>"), filename: "logo.svg", content_type: "image/svg+xml")

    expect(company).not_to be_valid
    expect(company.errors).to be_added(:logo, :not_resizable)
  end

  it "takes a logo for a dark background only in a format it can resize" do
    company = build(:company)
    company.logo_on_dark.attach(io: StringIO.new("<svg xmlns='http://www.w3.org/2000/svg'/>"), filename: "logo.svg", content_type: "image/svg+xml")

    expect(company).not_to be_valid
    expect(company.errors.full_messages).to eq(["Logo on dark must be a PNG, JPEG or WebP, so it can be resized"])
  end

  describe ".identify" do
    let_it_be(:cisco) { create(:company, slug: "cisco", name: "Cisco") }

    it "finds a company by its slug, whatever the legal suffix or punctuation" do
      expect(described_class.identify("Cisco, Inc.")).to eq(cisco)
      expect(described_class.identify("  cisco ")).to eq(cisco)
    end

    it "finds a company by an alias, the way other sources spell it" do
      cisco.aliases.create!(name: "Cisco Meraki")

      expect(described_class.identify("Cisco Meraki HQ".delete_suffix(" HQ"))).to eq(cisco)
      expect(described_class.identify("cisco meraki")).to eq(cisco)
    end

    it "drops a parenthetical, so a former name does not hide the company" do
      fin = create(:company, slug: "fin", name: "Fin")

      expect(described_class.identify("Fin (ex Intercom)")).to eq(fin)
    end

    it "finds nothing for a blank or an unknown name" do
      expect(described_class.identify("")).to be_nil
      expect(described_class.identify("Nobody Labs")).to be_nil
    end
  end

  it "keeps a funding stage only from the list" do
    expect(build(:company, funding_stage: "series_a")).to be_valid
    expect(build(:company, funding_stage: "series_z")).not_to be_valid
    expect(build(:company, url: nil)).to be_valid
  end

  describe "#funding_raised?" do
    it "is true when the funding is an amount of money" do
      expect(build(:company, funding: "$4.4M seed")).to be_funding_raised
      expect(build(:company, funding: "Bootstrapped")).not_to be_funding_raised
      expect(build(:company, funding: nil)).not_to be_funding_raised
    end
  end

  describe ".listed_startups" do
    it "lists a Ruby product company once someone from it spoke, a talk was its demo, or it gave a Startups on Rails interview" do
      speaker_company = create(:company, ruby_product: true)
      demo_company = create(:company, ruby_product: true)
      interviewed = create(:company, ruby_product: true, startups_on_rails_interview: true)
      create(:company, ruby_product: false, startups_on_rails_interview: true)
      create(:company, ruby_product: true)
      consultancy = create(:company, ruby_product: false)
      talk = create(:talk)
      talk.speakers.create!(person: create(:person), company: speaker_company)
      talk.speakers.create!(person: create(:person), company: consultancy)
      create(:talk, kind: "demo", company: demo_company)

      expect(described_class.listed_startups).to contain_exactly(speaker_company, demo_company, interviewed)
    end
  end

  describe ".featured_on_job_board" do
    let(:now) { Time.zone.local(2026, 12, 22, 12) }

    before { travel_to(now) }

    it "has the job board sponsors, and the hosts for a year after their event" do
      sponsor = create(:sponsorship).company
      recent_host, workshop_host, hack_day_host, past_host, upcoming_host, party_host = create_list(:company, 6)
      create(:event, host_company: recent_host, starts_at: 11.months.ago(now))
      create(:event, host_company: workshop_host, kind: "workshop", starts_at: 1.year.ago(now) - 1.hour)
      create(:event, host_company: hack_day_host, kind: "hackathon", starts_at: 1.month.ago(now))
      create(:event, host_company: past_host, starts_at: 13.months.ago(now))
      create(:event, host_company: upcoming_host, starts_at: 1.month.since(now))
      create(:event, host_company: party_host, kind: "social", starts_at: 1.month.ago(now))
      create(:sponsorship, sponsor_tier: create(:sponsor_tier, job_board: false))

      expect(described_class.featured_on_job_board).to contain_exactly(sponsor, recent_host, workshop_host, hack_day_host)
    end
  end

  describe "#may_post_from?" do
    let(:company) { create(:company, slug: "good-co") }

    before do
      create(:company_domain, company:, domain: "good.example")
      create(:job_board, kind: "greenhouse", org: "ours", company:)
      create(:job_board, kind: "greenhouse", org: "theirs", company: create(:company))
    end

    {
      "https://good.example/jobs/1" => true,
      "https://careers.good.example/jobs/1" => true,
      "https://notgood.example/jobs/1" => false,
      "https://good.example@evil.example/jobs/1" => false,
      "https://job-boards.greenhouse.io/ours/jobs/1" => true,
      "https://job-boards.greenhouse.io/theirs/jobs/1" => false,
      "https://job-boards.greenhouse.io/ours/../theirs/jobs/1" => false,
      "https://job-boards.greenhouse.io/ours/%2e%2e/theirs/jobs/1" => false,
      "https://job-boards.greenhouse.io/ours-too/jobs/1" => false,
      "https://boards.greenhouse.io/embed/job_app?for=theirs" => false,
      "https://jobs.lever.co/goodco/1" => true,
      "https://jobs.lever.co/unclaimed/1" => false,
      "https://thatch.com/jobs/1" => false,
      "mailto:bad" => false
    }.each do |url, allowed|
      it("#{allowed ? "takes" : "refuses"} #{url}") { expect(company.may_post_from?(url)).to be(allowed) }
    end
  end

  describe "#hiring?" do
    it "is false once the posting of its only live job is gone" do
      company = create(:company)
      job = create(:job, company:)

      expect { job.update!(gone_from_board_at: Time.current) }.to change { company.reload.hiring? }.from(true).to(false)
    end
  end

  describe "#fill_in!" do
    it "writes only the facts that are blank, and never a blank over a fact" do
      company = create(:company, funding_stage: "seed", growth_stage: nil, industry: nil)

      company.fill_in!(funding_stage: "series_a", growth_stage: "early", industry: nil)

      expect(company.reload).to have_attributes(funding_stage: "seed", growth_stage: "early", industry: nil)
    end

    it "keeps a fact that an organizer saved after the record was loaded" do
      company = create(:company, funding_stage: nil)
      described_class.find(company.id).update!(funding_stage: "series_a")

      company.fill_in!(funding_stage: "seed")

      expect(company.reload.funding_stage).to eq("series_a")
    end
  end

  it "is a host once it hosted a meetup or a workshop, and a party does not count" do
    meetup_host = create(:company)
    workshop_host = create(:company)
    party_host = create(:company)
    create(:event, kind: "meetup", host_company: meetup_host)
    create(:event, kind: "workshop", host_company: workshop_host)
    create(:event, kind: "social", host_company: party_host)

    expect(described_class.hosts).to contain_exactly(meetup_host, workshop_host)
  end
end
