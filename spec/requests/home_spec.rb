require "rails_helper"

describe "/" do
  describe "GET /" do
    let(:request) { get "/" }

    it { is_expected.to have_http_status(:ok) }

    context "with the upcoming conference and its ticket tier, last year's sponsors, the opening address and a meetup ahead" do
      before do
        conference = create(:conference, year: 2027, starts_on: 1.year.from_now.to_date)
        create(:ticket_tier, conference:, ends_on: 1.month.from_now.to_date)
        sponsored_conference = create(:conference, year: 2026, starts_on: 1.month.ago.to_date, ends_on: 1.month.ago.to_date + 1)
        create(:sponsorship, sponsor_tier: create(:sponsor_tier, conference: sponsored_conference, organizers: true), company: create(:company, :with_logo))
        create(:sponsorship, sponsor_tier: create(:sponsor_tier, conference: sponsored_conference), company: create(:company, :with_logo))
        create(:sponsorship, sponsor_tier: create(:sponsor_tier, conference: sponsored_conference), company: create(:company, url: nil))
        create(:event, starts_at: 1.week.from_now)
        create(:job)
        create(:job, title: "New Grad Engineer")
        create(:post)
        create(:video, :with_chapters)
        create(:video, youtube_id: Video::OPENING_ADDRESS_2026_YOUTUBE_ID, duration_seconds: 107)
      end

      it { is_expected.to have_http_status(:ok) }
    end

    context "when the next conference has no record yet" do
      before { create(:conference, year: 2027, starts_on: Date.new(2027, 9, 9), ends_on: Date.new(2027, 9, 9)) }

      it "sells the sponsorship of the latest conference until its last day" do
        travel_to Time.utc(2027, 9, 9, 20)
        get "/index.md"
        expect(response.body).to include("Sponsor the 2027 conference")

        travel_to Time.utc(2027, 9, 11)
        get "/index.md"
        expect(response.body).not_to include("Sponsor the 2027 conference")
      end
    end

    context "without a conference" do
      before { Conference.delete_all }

      it { is_expected.to have_http_status(:ok) }
    end

    context "N+1", :n_plus_one do
      populate do |n|
        conference = Conference.find_by(year: 2026) || create(:conference, year: 2026, starts_on: 1.month.ago.to_date, ends_on: 1.month.ago.to_date)
        tier = create(:sponsor_tier, conference:)
        create_list(:company, n, :with_logo).each { create(:sponsorship, sponsor_tier: tier, company: it) }
        Conference.find_by(year: 2027) || create(:conference, year: 2027, starts_on: 1.year.from_now.to_date)
        create_list(:event, n, starts_at: 1.week.from_now)
        create_list(:job, n)
        create_list(:post, n)
        recording = create(:video, recorded_on: Date.new(2026, 12, 1) + n)
        create_list(:video_chapter, n, video: recording).each { create(:talk_speaker, talk: it.talk, company: create(:company)) }
      end

      specify do
        expect { get "/" }.to perform_constant_number_of_queries
      end

      specify ".md" do
        expect { get "/index.md" }.to perform_constant_number_of_queries
      end
    end
  end
end

describe "/index.md" do
  describe "GET /" do
    let(:request) { get "/index.md" }

    it "gives agents the case for Ruby with the measured numbers" do
      create(:video, youtube_id: Video::OPENING_ADDRESS_2026_YOUTUBE_ID)

      request

      expect(response.body).to include("Ruby’s best years might be ahead of it", "/videos?v=#{Video::OPENING_ADDRESS_2026_YOUTUBE_ID}", "**4x**: Ruby with ZJIT against CPython", "requests a second for Rails against FastAPI")
    end

    it "gives agents the new jobs, the latest post and the latest recording" do
      job = create(:job, title: "Staff Engineer")
      post = create(:post, published_at: 1.day.ago)
      chapter = create(:video_chapter, video: create(:video), start_second: 90)

      request

      expect(response.body).to include("[Staff Engineer]", "/jobs##{job.slug}", "/blog/#{post.slug}.md", chapter.watch_url)
    end
  end
end
