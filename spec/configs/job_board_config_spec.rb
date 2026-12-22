require "rails_helper"

describe JobBoardConfig do
  it "keeps the scan and the review off until the credentials turn them on, and reviews 15 jobs a day" do
    expect(described_class.new).to have_attributes(scan?: false, review?: false, review_daily_limit: 15)
  end

  it "takes a review model that RubyLLM knows, so that a typo fails here and not in the morning run" do
    expect(RubyLLM.models.find(described_class.new.review_model, provider: :anthropic).supports?(:structured_output)).to be(true)
  end
end
