require "rails_helper"

describe "/meetup" do
  describe "GET /" do
    let(:request) { get "/meetup" }

    it { is_expected.to have_http_status(:ok) }

    context "with a meetup ahead, recordings and hosts" do
      before do
        create(:event, starts_at: 1.week.from_now, cover_url: "https://images.lumacdn.com/cover.png", spots_remaining: 12)
        create(:video, :with_chapters)
        create(:company, :host, :with_logo)
      end

      it { is_expected.to have_http_status(:ok) }
    end

    context "with a meetup host that has no profile yet" do
      before { create(:event, host_company: create(:company)) }

      it { is_expected.to have_http_status(:ok) }
    end

    context "N+1", :n_plus_one do
      populate do |n|
        create_list(:event, n, starts_at: 1.week.from_now)
        create_list(:company, n, :host, :with_logo).each do |company|
          create(:open_source_project, company:)
          create(:job, company:)
          talk = create(:talk, event: company.hosted_events.first)
          create(:talk_speaker, talk:, company:)
          create(:video_chapter, talk:, video: create(:video, event: talk.event))
        end
      end

      specify do
        expect { get "/meetup" }.to perform_constant_number_of_queries
      end

      specify "/meetup.md" do
        expect { get "/meetup.md" }.to perform_constant_number_of_queries
      end
    end
  end
end
