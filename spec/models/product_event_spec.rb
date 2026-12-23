require "rails_helper"

describe ProductEvent do
  describe ".record_visit" do
    let(:user) { create(:user) }

    it "keeps one visit per person and Pacific day" do
      [Time.utc(2026, 12, 2, 6), Time.utc(2026, 12, 2, 7), Time.utc(2026, 12, 2, 9)].each do |time|
        travel_to(time) { described_class.record_visit(user) }
      end

      expect(user.product_events.order(:occurred_on).pluck(:occurred_on)).to eq([Date.new(2026, 12, 1), Date.new(2026, 12, 2)])
    end
  end
end
