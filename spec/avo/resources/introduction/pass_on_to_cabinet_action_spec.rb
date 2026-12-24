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

    it "sends nothing when the company has no recruiter here" do
      expect { handle }.not_to have_enqueued_mail
      expect(introduction.reload).to be_requested
    end
  end
end
