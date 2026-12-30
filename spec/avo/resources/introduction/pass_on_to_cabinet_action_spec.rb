require "rails_helper"

describe Avo::Resources::Introduction::PassOnToCabinetAction do
  subject(:action) { described_class.new }

  describe "#handle" do
    let(:introduction) { create(:introduction) }
    let(:handle) { action.handle(query: [introduction]) }

    it "passes the request on and tells the person" do
      create(:recruiter, company: create(:company_domain, company: introduction.company).company)

      expect { handle }.to have_enqueued_mail(IntroductionMailer, :passed_on_to_cabinet).with(params: {introduction:}, args: []).once
      expect(introduction.company.candidates).to eq([introduction])
    end

    it "names the address that the person removed" do
      create(:recruiter, company: create(:company_domain, company: introduction.company).company)
      introduction.update_column(:contact_email, "removed@example.com")

      expect { handle }.not_to have_enqueued_mail
      expect(action.response[:messages]).to include(hash_including(type: :error, body: include("Contact email")))
    end

    it "sends nothing when the company has no recruiter here" do
      expect { handle }.not_to have_enqueued_mail
      expect(introduction.reload).to be_requested
    end
  end
end
