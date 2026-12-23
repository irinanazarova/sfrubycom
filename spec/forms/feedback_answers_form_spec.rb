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

    it "counts a line break as one character, as the browser does" do
      answers["first_use"] = "#{"a" * (Feedback::MESSAGE_MAX_LENGTH - 2)}\r\nb"

      expect(form.save).to be_truthy
    end

    it "reports an answer that is too long and keeps nothing" do
      answers["missing"] = "a" * (Feedback::MESSAGE_MAX_LENGTH + 1)

      expect(form.save).to be(false)
      expect(form.errors).to be_of_kind(:message, :too_long)
      expect(Feedback.count).to eq(0)
    end

    it "needs one answer" do
      answers["first_use"] = ""

      expect(form.save).to be(false)
      expect(form.errors).to be_of_kind(:base, :nothing_answered)
    end
  end
end
