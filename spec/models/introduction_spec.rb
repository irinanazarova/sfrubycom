require "rails_helper"

describe Introduction do
  subject(:introduction) { create(:introduction) }

  describe "validations" do
    let(:user) { introduction.user }

    it "takes an address that the person confirmed" do
      unconfirmed = create(:user_email, :unconfirmed, user:)

      expect(build(:introduction, user:, contact_email: unconfirmed.email).tap(&:validate).errors).to include(:contact_email)
      expect(build(:introduction, user:, contact_email: create(:user_email, user:).email)).to be_valid
    end

    it "needs a job on the board and a headline in the profile" do
      expect(build(:introduction, job: create(:job, :archived)).tap(&:validate).errors).to be_of_kind(:job, :not_listed)
      expect(build(:introduction, user: create(:user)).tap(&:validate).errors).to be_of_kind(:base, :profile_without_headline)
    end

    it "keeps one open introduction per person and job" do
      expect(build(:introduction, user:, job: introduction.job)).not_to be_valid

      introduction.withdraw

      expect(build(:introduction, user:, job: introduction.job)).to be_valid
    end
  end

  describe "#pass_on_by_email" do
    it "keeps the contact, once" do
      expect(introduction.pass_on_by_email(company_contact_email: " Sam@Example.com ")).to be_truthy
      expect(introduction).to have_attributes(status: "passed_on", company_contact_email: "sam@example.com")

      expect(introduction.pass_on_by_email(company_contact_email: "other@example.com")).to be_falsey
      expect(introduction.reload.company_contact_email).to eq("sam@example.com")
    end

    it "does not pass on what the person withdrew in the meantime" do
      described_class.find(introduction.id).withdraw

      expect(introduction.pass_on_by_email(company_contact_email: "sam@example.com")).to be_falsey
      expect(introduction.reload).to be_withdrawn
    end

    it "does not use an address that the person removed" do
      address = create(:user_email, user: introduction.user)
      introduction.update!(contact_email: address.email)
      address.destroy!

      expect(introduction.pass_on_by_email(company_contact_email: "sam@example.com")).to be_falsey
      expect(introduction.errors).to be_of_kind(:contact_email, :inclusion)
    end

    it "refuses a broken address" do
      expect(introduction.pass_on_by_email(company_contact_email: "sam at example")).to be_falsey
      expect(introduction.reload).to be_requested
    end
  end

  describe "#pass_on_to_cabinet" do
    it "needs an active recruiter of the company" do
      expect(introduction.pass_on_to_cabinet).to be_falsey

      company = create(:company_domain, company: introduction.company).company
      create(:recruiter, company:)

      expect(introduction.pass_on_to_cabinet).to be_truthy
      expect(introduction.company.candidates).to eq([introduction])
    end
  end

  describe "#review" do
    subject(:introduction) { create(:introduction, :in_cabinet) }

    let(:recruiter_user) { create(:user) }

    it "keeps each move of the stage, and no move when only the note changes" do
      introduction.review(stage: "interviewing", company_note: "Strong on Rails", by: recruiter_user)
      introduction.review(stage: "interviewing", company_note: "Call on Monday", by: recruiter_user)

      expect(introduction.stage_changes.sole).to have_attributes(stage: "interviewing", user: recruiter_user)
      expect(introduction.reload.company_note).to eq("Call on Monday")
    end

    it "stops when the person withdrew" do
      described_class.find(introduction.id).withdraw

      expect(introduction.review(stage: "hired", company_note: nil, by: recruiter_user)).to be_falsey
    end
  end

  describe "#decline" do
    it "leaves an introduction that went out" do
      introduction.pass_on_by_email(company_contact_email: "sam@example.com")

      expect(introduction.decline).to be_falsey
    end
  end

  describe "#report_outcome" do
    subject(:introduction) { create(:introduction, :passed_on) }

    it "keeps the time of the first meeting" do
      introduction.report_outcome("no_answer", at: Time.utc(2026, 12, 10))
      introduction.report_outcome("talked", at: Time.utc(2026, 12, 15))
      introduction.report_outcome("hired", at: Time.utc(2027, 1, 5))

      expect(introduction).to have_attributes(reported_outcome: "hired", outcome_reported_at: Time.utc(2026, 12, 15))
    end
  end

  describe "#shared_gatherings" do
    before { create(:check_in, email: introduction.user.email) }

    it "has the events only when the person shares them" do
      expect(introduction.shared_gatherings).to be_empty

      introduction.update!(shares_attendance: true)

      expect(introduction.shared_gatherings.size).to eq(1)
    end
  end

  describe "when the job is deleted" do
    it "keeps the title and the company" do
      introduction.job.destroy!

      expect(introduction.reload).to have_attributes(job: nil, job_title: be_present, company: be_present)
    end
  end
end
