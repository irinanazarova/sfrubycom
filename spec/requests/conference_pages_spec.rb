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
      end

      specify do
        expect { get "/2026" }.to perform_constant_number_of_queries
      end
    end
  end
end
