require "rails_helper"

describe VoxelScene do
  let(:scene) { described_class.new(cube_size_px: 10) }

  describe "#faces" do
    specify "a lone cube shows its top, left and right sides" do
      scene.add(0, 0, 0, :ruby)

      expect(scene.faces.map(&:side)).to eq(%i[top left right])
    end

    specify "a cube under another hides its top" do
      scene.add(0, 0, 0, :ruby).add(0, 0, 1, :ruby)

      expect(scene.faces.map { [it.side, it.corners.first] }).to eq([
        [:left, scene.project(0, 1, 1)], [:right, scene.project(1, 0, 1)],
        [:top, scene.project(0, 0, 2)], [:left, scene.project(0, 1, 2)], [:right, scene.project(1, 0, 2)]
      ])
    end

    specify "back cubes come before front cubes" do
      scene.add(1, 1, 0, :front).add(0, 0, 0, :back)

      expect(scene.faces.map(&:material).uniq).to eq(%i[back front])
    end

    specify "heights: keeps the cubes in the range" do
      scene.add(0, 0, 0, :below).add(0, 0, 3, :above)

      expect(scene.faces(heights: 3..).map(&:material).uniq).to eq([:above])
    end
  end

  describe "#bounds" do
    specify do
      scene.add(0, 0, 0, :ruby)

      expect(scene.bounds.to_svg).to eq("-8.7 -10.0 17.3 20.0")
    end
  end

  describe VoxelScene::Face do
    specify "#points" do
      face = described_class.new(material: :ruby, side: :top, corners: [[1.234, 2], [3, 4.56]])

      expect(face.points).to eq("1.2,2 3,4.6")
    end
  end

  describe VoxelScene::Box do
    describe "#union" do
      it "is the smallest box that holds both" do
        box = described_class.new(x: 0, y: 0, width: 10, height: 5).union(described_class.new(x: -4, y: 2, width: 6, height: 8))

        expect(box).to eq(described_class.new(x: -4, y: 0, width: 14, height: 10))
      end
    end
  end
end
