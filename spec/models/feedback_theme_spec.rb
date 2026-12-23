require "rails_helper"

describe FeedbackTheme do
  describe ".most_voices_first" do
    let(:loud) { create(:feedback_theme) }
    let(:common) { create(:feedback_theme) }
    let!(:silent) { create(:feedback_theme) }

    before do
      one_person = create(:user)
      create_list(:feedback, 3, theme: loud, user: one_person)
      create_list(:feedback, 2, theme: common)
      create(:feedback, theme: common, user: nil, audience: "engineer")
      create(:feedback, theme: common, user: create(:user, :admin))
    end

    it "counts people without organizers, and each message of a deleted account as one" do
      expect(described_class.most_voices_first.map { [it, it.voices_count] }).to eq([[common, 3], [loud, 1], [silent, 0]])
    end
  end
end
