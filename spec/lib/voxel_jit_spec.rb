require "rails_helper"

describe VoxelJit do
  describe "#block_faces" do
    specify "the blocks wrap into rows of four, the last row short" do
      block_counts = [12, 5].map { |blocks_count| described_class.new(blocks_count:).block_faces.size }

      expect(block_counts).to eq([12, 5])
      expect(described_class.new(blocks_count: 5).view_box.height).to be < described_class.new(blocks_count: 12).view_box.height
    end
  end

  describe "#compiled_timer_faces" do
    specify "a compiled call takes a third of the time of an interpreted one" do
      jit = described_class.new(blocks_count: 12)
      tops = ->(faces) { faces.count { it.side == :top } }

      expect(tops.call(jit.interpreted_timer_faces)).to eq(3 * tops.call(jit.compiled_timer_faces))
    end
  end
end
