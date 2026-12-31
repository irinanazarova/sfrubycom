require "rails_helper"

describe VoxelRow do
  let(:row) { described_class.new([2, 1], cube_size_px: 10, material: :ruby, gap: 1) }

  describe "#blocks" do
    specify "each block keeps its own end faces, so a block shows whole before the next one appears" do
      first_block_sides = row.blocks.first.map(&:side).tally

      expect(row.blocks.size).to eq(2)
      expect(first_block_sides).to eq(top: 2, left: 2, right: 1)
    end
  end

  describe "#end_x" do
    it { expect(row.end_x).to eq(4) }
  end
end
