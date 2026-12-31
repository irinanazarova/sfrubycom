module VoxelTiePlane
  def faces_under_tie = scene.faces(heights: ...cubes_per_1x)

  def faces_over_tie = scene.faces(heights: cubes_per_1x..)

  def waterline?(face) = face.side != :top && face.base_height == cubes_per_1x

  def tie_plane
    corners = [[ground_start, ground_back], [ground_end, ground_back], [ground_end, ground_front], [ground_start, ground_front]]
    VoxelScene::Face.new(material: :glass, side: :top, corners: corners.map { |x, y| scene.project(x, y, cubes_per_1x) })
  end

  private

  def cubes_high(value) = [(value * cubes_per_1x).round, 1].max

  def lay_ground
    (ground_start...ground_end).to_a.product((ground_back...ground_front).to_a).each { |x, y| scene.add(x, y, VoxelScene::GROUND_LEVEL, :ground) }
  end

  def raise_tower(x, value, material)
    footprint = (0...tower_width).to_a.product((0...tower_width).to_a)
    cubes_high(value).times do |z|
      footprint.each { |dx, dy| scene.add(x + dx, dy, z, material) }
    end
  end
end
