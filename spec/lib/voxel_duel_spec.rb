require "rails_helper"

describe VoxelDuel do
  let(:duel) do
    described_class.new(
      described_class::Tower.new(name: "FastAPI", figure: "909 requests/s", value: 1, material: :stone),
      described_class::Tower.new(name: "Rails", figure: "1,261 requests/s", value: 1.39, material: :ruby)
    )
  end

  describe "#faces_over_tie" do
    specify "only the challenger rises above the glass, by its lead over the baseline" do
      over_tie = duel.faces_over_tie

      expect(over_tie.map(&:material).uniq).to eq([:ruby])
      expect(over_tie.map(&:base_height).uniq.sort).to eq([7, 8, 9])
    end
  end

  describe "#delta_position" do
    specify "the lead is labeled to the left of the challenger, between its top and the glass" do
      challenger_points = duel.faces_over_tie.flat_map(&:corners)

      x, y = duel.delta_position

      expect(x).to be < challenger_points.map(&:first).min
      expect(y).to be_between(challenger_points.map(&:last).min, challenger_points.map(&:last).max)
    end
  end

  describe "#towers" do
    specify "the challenger stands first, at the back, so the baseline in front does not hide it" do
      expect(duel.towers.map(&:name)).to eq(["Rails", "FastAPI"])
    end
  end
end
