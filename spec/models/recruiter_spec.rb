require "rails_helper"

describe Recruiter do
  subject(:recruiter) { create(:recruiter) }

  let(:company) { recruiter.company }

  describe "#active?" do
    it "ends when the address, the domain or the recruiter goes" do
      expect(recruiter).to be_active

      expect { recruiter.user.update!(email: "me@elsewhere.example") }.to change(recruiter, :active?).to(false)
      expect { create(:user_email, user: recruiter.user, email: "me@#{company.domains.first.domain}") }.to change(recruiter, :active?).to(true)
      expect { recruiter.remove }.to change(recruiter, :active?).to(false)
    end

    it "takes no list of addresses" do
      recruiter.user.update_columns(email: "stranger@elsewhere.example,#{recruiter.user.email}")

      expect(recruiter).not_to be_active
    end

    it "takes no address of a subdomain or of a lookalike" do
      recruiter.user.update!(email: "me@not-#{company.domains.first.domain}")
      create(:user_email, user: recruiter.user, email: "me@mail.#{company.domains.first.domain}")
      create(:user_email, :unconfirmed, user: recruiter.user, email: "me@#{company.domains.first.domain}")

      expect(recruiter).not_to be_active
    end
  end

  describe ".admit!" do
    it "moves a person who changed the company, and starts their summaries there" do
      next_company = create(:company_domain).company

      travel_to(Time.zone.local(2026, 12, 20)) { described_class.admit!(user: recruiter.user, company: next_company) }

      expect(recruiter.reload).to have_attributes(company: next_company, covered_until: Time.zone.local(2026, 12, 20))
    end

    it "lets a removed recruiter in again" do
      recruiter.remove

      described_class.admit!(user: recruiter.user, company:)

      expect(recruiter.reload).to be_active
    end
  end

  describe "#take_new_candidate_ids" do
    let(:job) { create(:job, company:) }

    it "returns each candidate of the company once" do
      candidate = create(:introduction, :in_cabinet, job:)
      create(:introduction, :passed_on, job:)
      create(:introduction, job:)
      create(:introduction, :in_cabinet)

      expect(recruiter.take_new_candidate_ids).to eq([candidate.id])
      expect(recruiter.take_new_candidate_ids).to be_empty
    end

    it "gives nothing to a removed recruiter" do
      create(:introduction, :in_cabinet, job:)
      recruiter.remove

      expect(recruiter.take_new_candidate_ids).to be_empty
    end
  end

  describe "#summary_due?" do
    it "follows the frequency" do
      monday, tuesday = Date.new(2026, 12, 21), Date.new(2026, 12, 22)

      expect([recruiter.summary_due?(monday), recruiter.summary_due?(tuesday)]).to eq([true, true])
      recruiter.summary_frequency = "weekly"
      expect([recruiter.summary_due?(monday), recruiter.summary_due?(tuesday)]).to eq([true, false])
      recruiter.summary_frequency = "off"
      expect([recruiter.summary_due?(monday), recruiter.summary_due?(tuesday)]).to eq([false, false])
    end
  end
end
