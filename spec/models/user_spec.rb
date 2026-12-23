require "rails_helper"

describe User do
  let_it_be(:user) { create(:user, email: "ada@example.com") }

  describe ".with_confirmed_address" do
    before do
      create(:user_email, user:, email: "ada@work.example.com")
      create(:user_email, :unconfirmed, user:, email: "ada@old.example.com")
    end

    it "finds the user by the main address and by a confirmed one only" do
      expect(["Ada@example.com", "ada@work.example.com", "ada@old.example.com"].map { described_class.with_confirmed_address(it) }).to eq([user, user, nil])
    end

    it "keeps a confirmed address from another account" do
      expect(build(:user, email: "ada@work.example.com")).to be_invalid
      expect(build(:user, email: "ada@old.example.com")).to be_valid
    end
  end

  describe "#attended_gatherings" do
    let(:conference) { create(:conference, year: 2026) }
    let(:meetup) { create(:event, starts_at: Time.utc(2026, 12, 16, 2)) }

    before do
      create(:check_in, gathering: conference, email: "ada@example.com")
      create(:check_in, gathering: meetup, email: "ada@example.com")
      create(:check_in, gathering: meetup, email: "ada@work.example.com")
      create(:check_in, email: "ada@old.example.com")
      create(:check_in, email: "grace@example.com")
      create(:user_email, user:, email: "ada@work.example.com")
      create(:user_email, :unconfirmed, user:, email: "ada@old.example.com")
    end

    it "lists where the person checked in with a confirmed address, the newest first" do
      expect(user.attended_gatherings).to eq([meetup, conference])
    end

    it "adds the events that the person hosted, each event once" do
      hosted = create(:event, starts_at: Time.utc(2026, 8, 26, 2))
      create(:hosting, gathering: hosted, email: "ada@work.example.com")
      create(:hosting, gathering: meetup, email: "ada@example.com")
      create(:hosting, email: "ada@old.example.com")
      create(:hosting, email: "grace@example.com")

      expect(user.attended_gatherings).to eq([meetup, conference, hosted])
    end

    context "with talks" do
      let(:person) { create(:person, user:) }
      let(:earlier_conference) { create(:conference, year: 2025, starts_on: Date.new(2025, 11, 19)) }
      let(:earlier_meetup) { create(:event, starts_at: Time.utc(2025, 6, 19, 2)) }

      before do
        travel_to Time.utc(2026, 12, 22, 12)
        create(:talk_speaker, person:, talk: create(:talk, event: earlier_meetup))
        create(:talk_speaker, person:, talk: create(:talk, conference: earlier_conference, event: nil))
        create(:talk_speaker, talk: create(:talk, event: create(:event, starts_at: Time.utc(2025, 7, 19, 2))))
      end

      it "adds the events and the conferences where the person spoke" do
        expect(user.attended_gatherings).to eq([meetup, conference, earlier_conference, earlier_meetup])
      end

      it "leaves out a talk that has not happened yet" do
        create(:talk_speaker, person:, talk: create(:talk, event: create(:event, starts_at: Time.utc(2027, 1, 20, 2))))
        create(:talk_speaker, person:, talk: create(:talk, conference: create(:conference, year: 2027, starts_on: Date.new(2027, 9, 9)), event: nil))

        expect(user.attended_gatherings).to eq([meetup, conference, earlier_conference, earlier_meetup])
      end
    end
  end

  describe "#destroy" do
    it "removes the profile, the addresses, the invitation and the job tools, and keeps the talks, the feedback, the events and the history of changes" do
      person = create(:person, user:)
      create(:user_profile, user:)
      create(:user_email, user:)
      create(:invitation, user:)
      create(:job_mark, user:)
      create(:job_alert, user:)
      feedback = create(:feedback, user:)
      event = create(:job).then { user.product_events.create!(name: "apply_click", subject: it) }
      company = create(:company)
      company.name = "Renamed"
      company.save_with_revision(api_token: create(:api_token, user:, name: "Laptop"))

      user.reload.destroy!

      expect([User::Profile, User::Email, Invitation, JobMark, JobAlert].sum(&:count)).to eq(0)
      expect(person.reload.user_id).to be_nil
      expect(feedback.reload.user_id).to be_nil
      expect(event.reload).to have_attributes(user_id: nil, subject: nil)
      expect(company.revisions.sole).to have_attributes(author_name: "Laptop", api_token: nil)
    end
  end
end
