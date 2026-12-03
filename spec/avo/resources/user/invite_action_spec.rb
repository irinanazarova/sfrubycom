require "rails_helper"

describe Avo::Resources::User::InviteAction do
  subject(:action) { described_class.new }

  describe "#handle" do
    subject { action.handle(query: [], fields: {email: " Invited@Example.com "}) }

    it "sends an invitation with a registration link" do
      expect { subject }.to have_enqueued_mail(UserMailer, :invitation).with(params: {email: "invited@example.com"}, args: [kind_of(String)]).once

      expect(action.response[:messages]).to include(hash_including(type: :success))
    end

    context "when the user exists" do
      before { create(:user, email: "invited@example.com") }

      it "fails" do
        expect { subject }.not_to have_enqueued_mail(UserMailer, :invitation)

        expect(action.response[:messages]).to include(hash_including(type: :error))
      end
    end
  end
end
