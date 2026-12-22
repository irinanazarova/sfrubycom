require "rails_helper"

describe "/admin/recordings" do
  let(:user) { create(:user, :admin) }

  describe "GET /" do
    let(:request) { get "/admin/recordings" }

    it("asks guests to sign in") { is_expected.to redirect_to("/auth/sign_in") }

    context "as a regular user", :signed_in do
      let(:user) { create(:user) }

      it { is_expected.to have_http_status(:not_found) }
    end

    context "N+1", :n_plus_one, :signed_in do
      populate { |n| create_list(:video, n, :with_chapters) }

      specify { expect { get "/admin/recordings" }.to perform_constant_number_of_queries }
    end
  end

  describe "GET /:id/edit", :signed_in do
    let_it_be(:event) { create(:event) }
    let(:request) { get "/admin/recordings/#{event.id}/edit" }

    it { is_expected.to have_http_status(:ok) }

    it "is not found for a meetup that is not over" do
      event.update!(starts_at: 1.day.from_now, ends_at: 2.days.from_now)

      is_expected.to have_http_status(:not_found)
    end

    context "N+1", :n_plus_one do
      let_it_be(:video) { create(:video, event:) }

      populate do |n|
        create_list(:video_chapter, n, video:).each { create(:talk_speaker, talk: it.talk, company: create(:company)) }
      end

      let!(:edit_path) { "/admin/recordings/#{event.id}/edit" }

      specify { expect { get edit_path }.to perform_constant_number_of_queries }
    end
  end

  describe "PATCH /:id", :signed_in do
    let_it_be(:event) { create(:event, name: "SF Ruby Meetup @ Sentry", starts_at: Time.utc(2026, 2, 27, 2)) }
    let(:talks) do
      {"0" => {start: "6:49", title: "Fast Rails", speakers: "Ada Lovelace (Railsco), Grace Hopper", summary: "Ada makes Rails fast."},
       "1" => {start: "0:00", title: "News", speakers: "", open_mic: "1"},
       "2" => {start: "", title: "", speakers: ""}}
    end
    let(:form_params) { {youtube_url: "https://youtu.be/8YZKBtf2a_w?si=abc", talks:} }
    let(:params) { {recording: form_params} }
    let(:request) { patch "/admin/recordings/#{event.id}", params: }

    it "saves the video and its talks in the order of the recording" do
      expect { request }.to change(event.talks, :count).by(2)

      is_expected.to redirect_to("/admin/recordings/#{event.id}/edit")
      video = event.videos.sole
      expect(video).to have_attributes(youtube_id: "8YZKBtf2a_w", title: event.name, recorded_on: Date.new(2026, 2, 26))
      expect(video.chapters.map { [it.talk.title, it.start_second, it.open_mic, it.summary] })
        .to eq([["News", 0, true, nil], ["Fast Rails", 409, false, "Ada makes Rails fast."]])
      expect(video.chapters.last.talk).to have_attributes(slug: "meetup-2026-02-fast-rails", speaker_names: ["Ada Lovelace", "Grace Hopper"], speaker_company_names: ["Railsco"])
    end

    it "shows what to fix and saves nothing" do
      talks["0"].merge!(start: "soon", title: "")

      expect { request }.not_to change { [Talk.count, Video.count, Person.count] }
      is_expected.to have_http_status(:unprocessable_content)
    end

    it "matches known names in any case, and never by a first name alone" do
      ada = create(:person, name: "Ada Lovelace", slug: "ada")
      railsco = create(:company, name: "Rails Co", slug: "railsco-inc")
      talks["0"][:speakers] = "ada lovelace (rails co), Ada"

      expect { request }.to change(Person, :count).by(1).and change(Company, :count).by(0)
      expect(event.talks.find_by(title: "Fast Rails").speakers.first).to have_attributes(person: ada, company: railsco)
      expect(Person.last).to have_attributes(name: "Ada", slug: "ada-2")
    end

    it "asks for a name that makes a slug" do
      talks["0"][:speakers] = "_why, Jane ((Stealth))"

      expect { request }.not_to change(Talk, :count)
      is_expected.to have_http_status(:unprocessable_content)
    end

    it "keeps a talk with no start out of the recording until it gets one" do
      talk = create(:talk, event:)
      talks["1"] = {talk_id: talk.id, start: "", title: "Faster Rails", speakers: ""}
      request
      expect(talk.reload).to have_attributes(title: "Faster Rails", video_chapter: nil)

      patch "/admin/recordings/#{event.id}", params: {recording: {youtube_url: "8YZKBtf2a_w", talks: {"0" => talks["1"].merge(start: "9:00")}}}
      expect(talk.reload.video_chapter.start_second).to eq(540)
    end

    it "does not bring back a talk that someone deleted" do
      talks["0"][:talk_id] = 0

      expect { request }.not_to change(Talk, :count)
      is_expected.to have_http_status(:unprocessable_content)
    end

    it "takes no video that another page shows, and no text without a video" do
      create(:video, youtube_id: "8YZKBtf2a_w")
      expect { request }.not_to change(Talk, :count)
      expect(response).to have_http_status(:unprocessable_content)

      form_params[:youtube_url] = "https://example.com"
      patch("/admin/recordings/#{event.id}", params:)
      expect(response).to have_http_status(:unprocessable_content)
    end

    context "with a saved recording" do
      let_it_be(:railsco) { create(:company, name: "Rails & Co", slug: "railsco") }
      let_it_be(:video) { create(:video, event:, youtube_id: "8YZKBtf2a_w", title: "SF Ruby, February") }
      let_it_be(:fast_rails) { create(:video_chapter, video:, position: 0, start_second: 60, talk: create(:talk, event:, slug: "fast-rails", kind: "demo")).talk }
      let_it_be(:speaker) { create(:talk_speaker, talk: fast_rails, company: railsco, role: "CTO", person: create(:person, name: "Vova Dementyev", slug: "palkan")) }
      let_it_be(:old_talk) { create(:video_chapter, video:, position: 1, start_second: 900, talk: create(:talk, event:)).talk }

      let(:talks) do
        {"0" => {talk_id: fast_rails.id, start: "1:00", title: "Faster Rails", speakers: "Vova Dementyev (Rails & Co)"},
         "1" => {talk_id: old_talk.id, start: "15:00", title: old_talk.title, speakers: "", removed: "1"}}
      end

      it "edits a talk in place and deletes a removed one" do
        expect { request }.not_to change { [Person.count, Company.count, Video.count] }

        expect(video.reload.talks).to eq([fast_rails])
        expect(Talk.exists?(old_talk.id)).to be(false)
        expect(fast_rails.reload).to have_attributes(title: "Faster Rails", slug: "fast-rails", kind: "demo")
        expect(fast_rails.speakers.sole).to have_attributes(id: speaker.id, role: "CTO", company: railsco)
        expect(video.title).to eq("SF Ruby, February")
      end

      it "keeps the speakers of a row whose credits did not change" do
        fast_rails.speakers.sole.person.update!(name: "Vladimir (Vova)")
        fast_rails.speakers.sole.update!(company: nil)
        talks["0"][:speakers] = "Vladimir (Vova)"

        expect { request }.not_to change { fast_rails.reload.speakers.map { [it.person_id, it.company_id] } }
      end

      it "keeps a speaker whose namesake is on the site when a co-speaker joins" do
        create(:person, id: 0, name: "Vova Dementyev", slug: "vova-dementyev")
        talks["0"][:speakers] = "Vova Dementyev (Rails & Co), Grace Hopper"

        expect { request }.not_to change { fast_rails.reload.speakers.first.id }
        expect(fast_rails.speakers.map(&:position)).to eq([0, 1])
      end

      it "leaves the talks that the page did not send" do
        talks.delete("1")

        expect { request }.not_to change { Talk.exists?(old_talk.id) }
      end

      it "leaves the talks of another meetup" do
        other_talk = create(:talk)
        talks["1"][:talk_id] = other_talk.id

        expect { request }.not_to change { Talk.exists?(other_talk.id) }
      end
    end
  end
end
