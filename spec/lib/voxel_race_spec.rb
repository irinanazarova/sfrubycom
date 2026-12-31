require "rails_helper"

describe VoxelRace do
  let(:race) do
    described_class.new([
      described_class::Lane.new(name: "Fast", material: :ruby, steps_ms: [50, 60, 40]),
      described_class::Lane.new(name: "Slow", material: :stone, steps_ms: [100, 100])
    ])
  end

  describe "#placed_lanes" do
    specify "a step finishes at the running total of its lane" do
      expect(race.placed_lanes.map { it.steps.map(&:done_at_ms) }).to eq([[50, 110, 150], [100, 200]])
    end

    specify "a lane is as long as its total time, one cube for each 25 ms" do
      lengths = race.placed_lanes.map { |placed| placed.steps.sum { |step| step.faces.count { it.side == :top } } / described_class::LANE_WIDTH_CUBES }

      expect(lengths).to eq([6, 8])
    end
  end
end
