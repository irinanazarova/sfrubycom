require "rails_helper"

describe "/p" do
  describe "GET /:handle" do
    let(:owner) { create(:user) }
    let!(:profile) { create(:user_profile, :published, user: owner, handle: "ada", shows_attendance: false) }
    let(:meetup) { create(:event, name: "SF Ruby Meetup @ Sentry") }
    let(:request) { get "/p/Ada" }

    before { create(:check_in, gathering: meetup, email: owner.email) }

    it { is_expected.to have_http_status(:ok) }

    it "shows the events only when the person turned them on" do
      expect(subject.body).not_to include(meetup.name)

      profile.update!(shows_attendance: true)
      get "/p/ada"

      expect(response.body).to include(meetup.name)
    end

    context "when the profile is not public" do
      before { profile.update!(published: false) }

      it { is_expected.to have_http_status(:not_found) }

      it "is open to its owner" do
        sign_in(owner)

        is_expected.to have_http_status(:ok)
      end
    end

    context "N+1", :n_plus_one do
      before { profile.update!(shows_attendance: true) }

      populate do |n|
        person = create(:person, user: owner)
        create_list(:event, n).each do |event|
          create(:check_in, gathering: event, email: owner.email)
          talk = create(:talk, event:)
          create(:talk_speaker, talk:, person:)
          create(:video_chapter, talk:)
        end
      end

      specify { expect { get "/p/ada" }.to perform_constant_number_of_queries }
    end
  end
end
