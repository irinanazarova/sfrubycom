require "rails_helper"

describe Avo::Resources::Introduction::PassOnAction do
  subject(:action) { described_class.new }

  describe "#handle" do
    let(:introduction) { create(:introduction) }
    let(:organizer) { create(:user, :admin) }
    let(:handle) { action.handle(query: [introduction], fields: {company_contact_email: "sam@example.com"}, current_user: organizer) }

    it "sends one email" do
      expect { handle }.to have_enqueued_mail(IntroductionMailer, :introduction).with(params: {introduction:, organizer:}, args: []).once
      expect(introduction.reload).to be_passed_on
    end

    it "refuses requests to two companies, which would share one contact" do
      expect { action.handle(query: [introduction, create(:introduction)], fields: {company_contact_email: "sam@example.com"}, current_user: organizer) }
        .not_to have_enqueued_mail
      expect(introduction.reload).to be_requested
    end

    it "refuses a company with a recruiter here, who would not see the person in the cabinet" do
      create(:recruiter, company: create(:company_domain, company: introduction.company).company)

      expect { handle }.not_to have_enqueued_mail
      expect(introduction.reload).to be_requested
      expect(action.response[:messages]).to include(hash_including(type: :error, body: include("has recruiters here")))
    end

    it "sends nothing for a withdrawn request, and says why" do
      introduction.withdraw

      expect { handle }.not_to have_enqueued_mail
      expect(action.response[:messages]).to include(hash_including(type: :error, body: include("withdrawn")))
    end
  end
end
