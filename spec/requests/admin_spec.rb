require "rails_helper"

describe "/admin" do
  describe "GET /" do
    let(:request) { get "/admin" }

    it "is not found for regular users", :signed_in do
      is_expected.to have_http_status(:not_found)
    end

    context "when admin", :signed_in do
      let(:user) { create(:user, :admin) }

      it "is available" do
        is_expected.to have_http_status(:redirect)
        follow_redirect!
        expect(response).to have_http_status(:ok)
      end
    end

    it "asks guests to sign in" do
      is_expected.to redirect_to("/auth/sign_in")
    end
  end
end

describe "/admin resources", :signed_in do
  let(:user) { create(:user, :admin) }

  before do
    create(:proposal)
    company = create(:company, slug: "railsco")
    company.aliases.create!(name: "Rails Co HQ")
    company.create_host_profile!(summary: "Payroll for small teams.", tag: "Built with Rails")
    talk = create(:talk, event: create(:event, host_company: company))
    talk.speakers.create!(person: create(:person), company:)
    create(:video_chapter, talk:, video: create(:video, event: talk.event))
    create(:job, company:)
    create(:job_board, company:)
    create(:sponsorship, company:)
    create(:sponsor_package)
    create(:ticket_tier)
    create(:news_item, :with_reaction, company:)
    block = create(:schedule_block, :with_talk)
    create(:conversation_group, schedule_block: block)
    create(:conference_day, conference: block.conference)
    create(:conference_crew_member, conference: block.conference)
  end

  %w[companies host_profiles company_aliases events proposals talks people videos jobs job_boards conferences sponsor_tiers sponsorships sponsor_packages ticket_tiers news_items news_item_reactions
    conference_days schedule_blocks schedule_block_slots conversation_groups conference_crew_members].each do |resource|
    it "lists the #{resource}" do
      get "/admin/resources/#{resource}"

      expect(response).to have_http_status(:ok)
    end
  end

  {jobs: Job, companies: Company, people: Person}.each do |resource, model|
    it "opens a record of the #{resource} by its slug, as the links of the list do, and by its id" do
      record = model.first

      expect(get("/admin/resources/#{resource}/#{record.slug}")).to eq(200)
      expect(get("/admin/resources/#{resource}/#{record.id}")).to eq(200)
    end
  end

  it "finds the selected jobs of an action by their slugs" do
    jobs = [Job.first, create(:job)]

    expect(Avo::Resources::Job.find_records(jobs.map(&:slug))).to eq(jobs)
  end

  %w[ApproveAction HoldAction ArchiveAction].each do |action|
    it "shows the form of the job #{action}" do
      get "/admin/resources/jobs/actions/Avo::Resources::Job::#{action}"

      expect(response).to have_http_status(:ok)
    end
  end
end

describe "/admin sidebar", :signed_in do
  let(:user) { create(:user, :admin) }
  let(:menu) { Nokogiri::HTML(response.body).at(".avo-sidebar") }
  let(:to_dos) { menu.at(".sidebar-section").css("a").to_h { [it.text.squish, it["href"]] } }
  let(:request) { get "/admin/resources/users" }

  it "links the meetup recordings" do
    request

    expect(response.body).to include('href="/admin/recordings"')
  end

  it "has every resource and every page of the admin once" do
    request
    resources = Avo::BaseResource.descendants.select(&:visible_on_sidebar).map(&:route_key)
    pages = Rails.root.glob("app/views/avo/sidebar/items/_*.html.erb").map { it.basename(".html.erb").to_s.delete_prefix("_") }

    expect(AdminMenu.groups.flat_map(&:items)).to match_array(resources + pages)
  end

  it "says when nothing waits for an organizer" do
    request

    expect(to_dos).to be_empty
    expect(menu.text).to include("Nothing waits for you")
  end

  it "counts what waits for an organizer, and opens only that" do
    waiting = [create(:job, :proposed_by_scan), create(:introduction), create(:feedback)]
    create(:job)
    create(:introduction, status: "declined", job: Job.live.first)
    create(:feedback, read_at: Time.current)
    request

    expect(to_dos.keys).to eq(["Jobs to review (1)", "Introductions to pass on (1)", "Unread feedback (1)"])

    to_dos.values.zip(waiting).each do |path, record|
      get path
      row_ids = Nokogiri::HTML(response.body).css("tr[data-record-id]").pluck("data-record-id")

      expect(row_ids).to contain_exactly(record.to_param).or contain_exactly(record.id.to_s)
    end
  end

  it "highlights one link: what waits, or the page itself" do
    create(:job, :proposed_by_scan)
    request
    to_do_path = to_dos.fetch("Jobs to review (1)")

    {to_do_path => "Jobs to review (1)", "#{to_do_path}&page=1" => "Jobs to review (1)", "/admin/resources/jobs" => "Jobs"}.each do |path, name|
      get path
      expect(Nokogiri::HTML(response.body).at(".avo-sidebar").css("[aria-current]").map { it.text.squish }).to eq([name])
    end
  end

  it "folds the rare groups, except the one with the current page" do
    request
    expect(Nokogiri::HTML(response.body).at(".avo-sidebar").css(".sidebar-section:has([hidden]) .sidebar-section__title").map(&:text)).to eq(["Conference", "Settings and history"])

    get "/admin/resources/conferences"
    expect(Nokogiri::HTML(response.body).at(".avo-sidebar").css(".sidebar-section:has([hidden]) .sidebar-section__title").map(&:text)).to eq(["Settings and history"])
  end

  it "opens the admin on the jobs to review while there are any, else on all jobs" do
    get "/admin"
    expect(response).to redirect_to("/admin/resources/jobs")

    create(:job, :proposed_by_scan)
    get "/admin/resources/users"
    waiting_jobs = to_dos.fetch("Jobs to review (1)")
    get "/admin"
    expect(response).to redirect_to(waiting_jobs)
  end
end

describe "/admin/resources/videos/:id", :signed_in do
  let(:user) { create(:user, :admin) }

  it "lists the talk of a conference video, and no talks to detach from a meetup recording" do
    get "/admin/resources/videos/#{create(:video, :conference_talk).id}"
    expect(response.body).to include("/talks?")

    get "/admin/resources/videos/#{create(:video).id}"
    expect(response).to have_http_status(:ok)
    expect(response.body).not_to include("/talks?")
  end
end

describe "/dev/jobs" do
  describe "GET /" do
    let(:request) { get "/dev/jobs" }

    it "asks guests to sign in" do
      is_expected.to redirect_to("/auth/sign_in")
    end

    it "is not found for regular users", :signed_in do
      is_expected.to have_http_status(:not_found)
    end

    context "when admin", :signed_in do
      let(:user) { create(:user, :admin) }

      it "is available" do
        is_expected.to have_http_status(:ok).or have_http_status(:redirect)
      end
    end
  end
end
