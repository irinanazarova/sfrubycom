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

    it "sends nothing for a withdrawn request, and says why" do
      introduction.withdraw

      expect { handle }.not_to have_enqueued_mail
      expect(action.response[:messages]).to include(hash_including(type: :error, body: include("withdrawn")))
    end
  end
end
