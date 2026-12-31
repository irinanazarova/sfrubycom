require "rails_helper"

describe VoxelBarChart do
  let(:chart) do
    described_class.new([
      described_class::Bar.new(label: "Fast", value: 2.0, material: :ruby),
      described_class::Bar.new(label: "Slow", value: 0.5, material: :stone)
    ])
  end

  describe "#faces_over_tie" do
    specify "only a bar above 1x rises through the tie plane" do
      expect(chart.faces_over_tie.map(&:material).uniq).to eq([:ruby])
    end

    specify "a bar is three cubes high for each 1x" do
      tops = chart.faces_over_tie.select { it.side == :top }

      expect(tops.map { it.corners.first }.uniq).to contain_exactly(*[[0, 0], [0, 1], [1, 0], [1, 1]].map { |dx, dy| chart.scene.project(dx, dy, 6) })
    end
  end

  describe "#faces_under_tie" do
    specify "a bar under 1x still shows at least one cube" do
      slow = chart.faces_under_tie.select { it.material == :stone && it.side == :top }

      expect(slow.size).to eq(4)
    end
  end

  describe "#tie_plane" do
    [3, 5].each do |cubes_per_1x|
      specify "at #{cubes_per_1x} cubes per 1x, the glass covers every part of a bar under the tie" do
        scaled = described_class.new(chart.bars, cubes_per_1x:)
        glass = scaled.tie_plane.corners
        under_tie = scaled.faces_under_tie.reject { it.material == :ground }.flat_map(&:corners).uniq
        edges = glass.zip(glass.rotate)

        expect(under_tie).to all(satisfy do |(x, y)|
          edges.all? { |(x1, y1), (x2, y2)| (x2 - x1) * (y - y1) - (y2 - y1) * (x - x1) >= -0.001 }
        end)
      end
    end
  end

  describe "#waterline?" do
    specify "marks the side faces where a bar meets the tie plane, along their bottom edge" do
      waterline = chart.faces_over_tie.select { chart.waterline?(it) }
      tie_points = [0, 1, 2].product([0, 1, 2]).map { |x, y| chart.scene.project(x, y, described_class::CUBES_PER_1X) }

      expect(waterline.map(&:side).tally).to eq(left: 2, right: 2)
      expect(waterline.flat_map(&:bottom_edge)).to all(satisfy { |point| tie_points.include?(point) })
    end
  end

  describe "#placed_bars" do
    specify "labels each bar in order" do
      expect(chart.placed_bars.map { it.bar.label }).to eq(%w[Fast Slow])
    end
  end

  describe "#note_positions" do
    let(:bars) { chart.bars }
    let(:noted) { described_class.new(bars, note_count: 3) }

    it "adds a band above the scene for the notes, one line each, above the tallest bar" do
      expect(noted.view_box.height).to eq(chart.view_box.height + described_class::NOTE_INSET_PX + 3 * described_class::NOTE_LINE_PX)
      expect(noted.note_positions.size).to eq(3)
      expect(noted.note_positions.map(&:last).max).to be < noted.series_label_position.last
    end

    specify "without notes there is no band" do
      expect(chart.note_positions).to be_empty
    end
  end

  describe "#cubes_per_1x" do
    it "scales the heights and the tie plane together" do
      scaled = described_class.new(chart.bars, cubes_per_1x: 5)
      over_tie = scaled.faces_over_tie

      expect(over_tie.map(&:material).uniq).to eq([:ruby])
      expect(over_tie.map(&:base_height).max).to eq(2 * 5 - 1)
    end
  end
end
