require "rails_helper"

describe "/" do
  describe "GET /" do
    let(:request) { get "/" }

    it { is_expected.to have_http_status(:ok) }

    context "with the upcoming conference, its ticket tier, last year's sponsors and recap, and a meetup ahead" do
      before do
        conference = create(:conference, year: 2027, starts_on: 1.year.from_now.to_date)
        create(:ticket_tier, conference:, ends_on: 1.month.from_now.to_date)
        recap = create(:conference, year: 2026, starts_on: 1.month.ago.to_date, ends_on: 1.month.ago.to_date + 1)
        create(:sponsorship, sponsor_tier: create(:sponsor_tier, conference: recap, organizers: true), company: create(:company, :with_logo))
        create(:sponsorship, sponsor_tier: create(:sponsor_tier, conference: recap), company: create(:company, :with_logo, :with_logo_on_dark))
        create(:sponsorship, sponsor_tier: create(:sponsor_tier, conference: recap), company: create(:company, url: nil))
        talk = create(:talk, event: nil, conference: recap, kind: "keynote")
        create(:talk_speaker, talk:, company: create(:company))
        create(:video_chapter, talk:, video: create(:video, :conference_talk, conference: recap, duration_seconds: 1500))
        create(:event, starts_at: 1.week.from_now)
        create(:job)
        create(:job, title: "New Grad Engineer")
        create(:post)
        create(:video, :with_chapters)
        create(:cloud_card, :with_sprite, team: create(:conference_team, conference: recap))
      end

      it { is_expected.to have_http_status(:ok) }
    end

    it "has the time in San Francisco before any script runs" do
      create(:conference, year: 2027, starts_on: Date.new(2027, 9, 9))
      travel_to Time.utc(2026, 12, 23, 4, 5)

      request

      expect(response.body).to include("8:05 PM")
    end

    context "when the last conference is over and the next has no record" do
      before { create(:conference, year: 2027, starts_on: Date.new(2027, 9, 9), ends_on: Date.new(2027, 9, 9)) }

      it "sells its sponsorship until its last day" do
        travel_to Time.utc(2027, 9, 9, 20)
        get "/index.md"
        expect(response.body).to include("## Sponsor 2027")

        travel_to Time.utc(2027, 9, 11)
        get "/index.md"
        expect(response.body).not_to include("## Sponsor 2027")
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
        create_list(:company, n, :with_logo, :with_logo_on_dark).each { create(:sponsorship, sponsor_tier: tier, company: it) }
        create_list(:talk, n, event: nil, conference:).each do |talk|
          create(:talk_speaker, talk:, company: create(:company))
          create(:video_chapter, talk:, video: create(:video, :conference_talk, conference:))
        end
        create_list(:event, n, starts_at: 1.week.from_now)
        create_list(:job, n)
        create_list(:post, n)
        recording = create(:video, recorded_on: Date.new(2026, 12, 1) + n)
        create_list(:video_chapter, n, video: recording).each { create(:talk_speaker, talk: it.talk, company: create(:company)) }
        create_list(:conference_team, n, conference:).each { create(:cloud_card, :with_sprite, team: it) }
      end

      specify do
        expect { get "/" }.to perform_constant_number_of_queries
      end
    end
  end
end

describe "/index.md" do
  describe "GET /" do
    let(:request) { get "/index.md" }

    it "gives agents the new jobs, the latest post and the latest recording" do
      job = create(:job, title: "Staff Engineer")
      post = create(:post, published_at: 1.day.ago)
      chapter = create(:video_chapter, video: create(:video), start_second: 90)

      request

      expect(response.body).to include("[Staff Engineer]", "/jobs##{job.slug}", "/blog/#{post.slug}.md", chapter.watch_url)
    end
  end
end
