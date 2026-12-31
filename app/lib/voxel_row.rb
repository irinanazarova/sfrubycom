class VoxelRow
  attr_reader :scenes, :end_x

  def initialize(lengths, cube_size_px:, material:, gap: 0, y: 0, depth: 1, height: 1)
    x = 0
    @scenes = lengths.map do |length|
      scene = VoxelScene.new(cube_size_px:)
      (x...x + length).to_a.product((y...y + depth).to_a, (0...height).to_a).each { |cube| scene.add(*cube, material) }
      x += length + gap
      scene
    end
    @end_x = x - gap
  end

  def blocks = scenes.map(&:faces)

  def bounds = scenes.map(&:bounds).reduce(:union)
end
