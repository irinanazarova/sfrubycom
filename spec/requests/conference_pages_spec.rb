require "rails_helper"

describe "/2026" do
  describe "GET /" do
    let(:params) { {} }
    let(:request) { get "/2026", params: }

    it "is not found before the 2026 conference exists" do
      is_expected.to have_http_status(:not_found)
    end

    context "with the 2026 conference" do
      let_it_be(:conference) { create(:conference, year: 2026, starts_on: Date.new(2026, 11, 10), ends_on: Date.new(2026, 11, 12)) }
      let_it_be(:block) { create(:schedule_block, :with_talk, conference:) }

      before_all do
        create(:conference, year: 2027)
        create(:conference_day, conference:, links: [{"label" => "Send an email", "url" => "mailto:hi@sfruby.com"}])
        create(:conference_day, conference:, date: conference.ends_on)
        create(:schedule_block, :pause, conference:, starts_at: block.starts_at - 1.hour)
        create(:schedule_block, :event, conference:, starts_at: block.starts_at + 1.day)
        create(:conversation_group, schedule_block: block, host_names: [])
        create(:sponsorship, sponsor_tier: create(:sponsor_tier, conference:), company: create(:company, :with_logo))
        create(:conference_crew_member, :with_sprite, conference:)
      end

      it { is_expected.to have_http_status(:ok) }

      specify "?speaker=" do
        params[:speaker] = block.talks.first.speakers.first.person.slug

        is_expected.to have_http_status(:ok)
      end

      specify "?speaker= of nobody on the schedule" do
        params[:speaker] = "nobody"

        is_expected.to have_http_status(:ok)
      end

      specify ".md" do
        create(:conference_team, conference:)

        get "/2026.md"

        expect(response).to have_http_status(:ok)
        expect(response.media_type).to eq("text/markdown")
      end
    end

    context "N+1", :n_plus_one do
      let_it_be(:conference) { create(:conference, year: 2026, starts_on: Date.new(2026, 11, 10), ends_on: Date.new(2026, 11, 12)) }

      before_all { create(:conference_day, conference:) }

      populate do |n|
        create_list(:schedule_block, n, :with_talk, conference:).each do |block|
          create(:conversation_group, schedule_block: block)
          create(:talk_speaker, :with_sprite, :with_share_card, talk: block.talks.first, person: create(:person, :with_photo))
          create(:video_chapter, talk: block.talks.first, video: create(:video, :conference_talk, conference:, duration_seconds: 1800))
        end
        create_list(:conference_crew_member, n, :with_sprite, conference:)
        create(:sponsorship, sponsor_tier: create(:sponsor_tier, conference:), company: create(:company, :with_logo))
        create(:conference_team, conference:)
      end

      specify do
        expect { get "/2026" }.to perform_constant_number_of_queries
      end

      specify "/2026.md" do
        expect { get "/2026.md" }.to perform_constant_number_of_queries
      end
    end
  end
end

describe "/schedule-2025" do
  describe "GET /" do
    let(:request) { get "/schedule-2025" }

    it "is not found before the 2025 conference exists" do
      is_expected.to have_http_status(:not_found)
    end

    context "with the 2025 conference" do
      let_it_be(:conference) { create(:conference, year: 2025, starts_on: Date.new(2025, 11, 19), ends_on: Date.new(2025, 11, 21)) }

      before_all do
        create(:conference_day, conference:)
        main = create(:schedule_block, :with_talk, conference:, track: "main")
        create(:schedule_block, :with_talk, conference:, track: "blackbox", starts_at: main.starts_at)
      end

      it { is_expected.to have_http_status(:ok) }
    end

    context "N+1", :n_plus_one do
      let_it_be(:conference) { create(:conference, year: 2025, starts_on: Date.new(2025, 11, 19), ends_on: Date.new(2025, 11, 21)) }

      before_all { create(:conference_day, conference:) }

      populate do |n|
        create_list(:schedule_block, n, :with_talk, conference:, track: "main").each do |block|
          create_list(:talk_speaker, 2, talk: block.talks.first).each { it.update!(person: create(:person, :with_photo)) }
        end
      end

      specify do
        expect { get "/schedule-2025" }.to perform_constant_number_of_queries
      end
    end
  end
end

describe "/speakers-2025" do
  describe "GET /" do
    let(:request) { get "/speakers-2025" }

    it "is not found before the 2025 conference exists" do
      is_expected.to have_http_status(:not_found)
    end

    context "with the 2025 conference" do
      let_it_be(:conference) { create(:conference, year: 2025) }

      before_all do
        create(:schedule_block, :with_talk, conference:)
        keynote = create(:talk, event: nil, conference:, kind: "keynote")
        create(:talk_speaker, talk: keynote, person: create(:person, socials: ["https://x.com/speaker"]), bio: "Builds Rails apps.")
      end

      it { is_expected.to have_http_status(:ok) }
    end

    context "N+1", :n_plus_one do
      let_it_be(:conference) { create(:conference, year: 2025) }

      populate do |n|
        create_list(:schedule_block, n, :with_talk, conference:)
        create_list(:talk, n, event: nil, conference:, kind: "demo").each { create(:talk_speaker, talk: it, company: create(:company), person: create(:person, :with_photo)) }
      end

      specify do
        expect { get "/speakers-2025" }.to perform_constant_number_of_queries
      end
    end
  end
end

describe "/speakers-2026" do
  describe "GET /" do
    let(:request) { get "/speakers-2026" }

    it "is not found before the 2026 conference exists" do
      is_expected.to have_http_status(:not_found)
    end

    context "with the 2026 conference" do
      let_it_be(:conference) { create(:conference, year: 2026) }

      before_all do
        create(:schedule_block, :with_talk, conference:)
        create(:talk_speaker, talk: create(:talk, event: nil, conference:), person: create(:person, :with_photo))
      end

      it { is_expected.to have_http_status(:ok) }
    end

    context "N+1", :n_plus_one do
      let_it_be(:conference) { create(:conference, year: 2026) }

      populate do |n|
        create_list(:schedule_block, n, :with_talk, conference:).each do |block|
          create(:talk_speaker, :with_sprite, talk: block.talks.first, company: create(:company), person: create(:person, :with_photo))
        end
      end

      specify do
        expect { get "/speakers-2026" }.to perform_constant_number_of_queries
      end
    end
  end
end
