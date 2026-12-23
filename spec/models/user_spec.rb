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
