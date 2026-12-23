require "rails_helper"

describe IntroductionMailer do
  describe "#introduction" do
    let(:introduction) { create(:introduction, :passed_on, contact_email: create(:user_email, user:, email: "ada@work.example").email, user:) }
    let(:user) { create(:user, :with_profile, name: "Ada", email: "ada@private.example") }

    subject(:mail) { described_class.with(introduction:, organizer: build(:user, name: "Olga")).introduction }

    it "goes to both, at the address that the person chose" do
      expect(mail.to).to eq(["recruiter@example.com", "ada@work.example"])
      expect(mail.reply_to).to eq(mail.to)
      expect(mail.to_s).not_to include("ada@private.example")
    end

    it "links the profile page only when it is public" do
      expect(mail.text_part.body.decoded).not_to include("/p/")

      user.profile.update!(published: true)

      expect(described_class.with(introduction: introduction.reload, organizer: build(:user)).introduction.text_part.body.decoded).to include("/p/")
    end

    it "counts the events that the person shares" do
      create(:check_in, email: user.email)
      introduction.update!(shares_attendance: true)

      expect(mail.text_part.body.decoded).to include("Came to 1 of our events")
    end

    it "says nothing about events that the person does not share" do
      create(:check_in, email: user.email)

      expect(mail.text_part.body.decoded).not_to include("our events")
    end
  end
end
