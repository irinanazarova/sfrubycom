require "rails_helper"

describe FeedbackAnswersForm do
  let(:user) { create(:user) }
  let(:answers) { {"first_use" => "Find a remote job", "missing" => " "} }

  subject(:form) { described_class.new(user:, answers:) }

  describe "#save" do
    it "keeps each given answer with its question" do
      form.save

      expect(user.feedbacks.sole).to have_attributes(kind: "answer", question: "first_use", message: "Find a remote job")
    end

    it "needs one answer" do
      answers["first_use"] = ""

      expect(form.save).to be(false)
      expect(form.errors).to be_of_kind(:base, :nothing_answered)
    end
  end
end
