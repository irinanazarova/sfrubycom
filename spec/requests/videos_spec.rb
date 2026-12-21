require "rails_helper"

describe "/videos" do
  describe "GET /" do
    let(:params) { {} }
    let(:request) { get "/videos", params: }

    context "with videos" do
      before do
        create(:video_chapter, video: create(:video, youtube_id: "meetup00001"), start_second: 60)
        create(:video, :interview, youtube_id: "interview01", presenter_company: create(:company))
      end

      it { is_expected.to have_http_status(:ok) }

      specify "?category=meetups&v=meetup00001&t=60" do
        params.merge!(category: "meetups", v: "meetup00001", t: "60")

        is_expected.to have_http_status(:ok)
      end
    end

    context "N+1", :n_plus_one do
      populate do |n|
        create_list(:video, n).each do |video|
          talk = create(:talk, event: video.event)
          talk.speakers.create!(person: create(:person), company: create(:company))
          create(:video_chapter, video:, talk:, start_second: 60)
        end
        create_list(:video, n, :conference_talk).each { create(:video_chapter, video: it, talk: create(:talk, conference: it.conference)) }
        create_list(:video, n, :interview) { it.presenter_company = create(:company) }
      end

      specify do
        expect { get "/videos" }.to perform_constant_number_of_queries
      end

      specify "/videos.md" do
        expect { get "/videos.md" }.to perform_constant_number_of_queries
      end
    end
  end
end
