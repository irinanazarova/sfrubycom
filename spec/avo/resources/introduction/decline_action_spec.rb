require "rails_helper"

describe Avo::Resources::Introduction::DeclineAction do
  subject(:action) { described_class.new }

  describe "#handle" do
    it "writes only to the people whose request was open" do
      requested = create(:introduction)
      passed_on = create(:introduction, :passed_on)

      expect { action.handle(query: [requested, passed_on]) }.to have_enqueued_mail(IntroductionMailer, :declined).with(params: {introduction: requested}, args: []).once
      expect(action.response[:messages]).to include(hash_including(type: :error, body: include("passed on")))
    end
  end
end
