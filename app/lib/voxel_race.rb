class VoxelRace
  Lane = Data.define(:name, :material, :steps_ms) do
    def done_at_ms = steps_ms.each_with_object([]) { |step_ms, sums| sums << (sums.last || 0) + step_ms }

    def total_ms = steps_ms.sum
  end
  Step = Data.define(:faces, :done_at_ms)
  PlacedLane = Data.define(:lane, :steps, :name_position, :time_position)

  CUBE_SIZE_PX = 8
  MS_PER_CUBE = 25
  LANE_WIDTH_CUBES = 2
  LANE_HEIGHT_CUBES = 2
  LANE_PITCH_CUBES = 6
  GROUND_MARGIN_CUBES = 2
  LABEL_GAP_CUBES = 0.8
  NAME_FONT_PX = 13
  TIME_FONT_PX = 14
  LABEL_ROOM_PX = {left: 270, right: 110, top: 20, bottom: 50}.freeze

  attr_reader :lanes

  def initialize(lanes)
    @lanes = lanes
    @rows = lanes.each_with_index.map do |lane, index|
      VoxelRow.new(cube_lengths(lane), cube_size_px: CUBE_SIZE_PX, material: lane.material, y: lane_y(index), depth: LANE_WIDTH_CUBES, height: LANE_HEIGHT_CUBES)
    end
    @ground = VoxelScene.new(cube_size_px: CUBE_SIZE_PX)
    lay_ground
  end

  def ground_faces = @ground.faces

  def placed_lanes
    lanes.zip(@rows).each_with_index.map do |(lane, row), index|
      PlacedLane.new(
        lane:,
        steps: row.blocks.zip(lane.done_at_ms).map { |faces, done_at| Step.new(faces:, done_at_ms: done_at) },
        name_position: @ground.project(-GROUND_MARGIN_CUBES - LABEL_GAP_CUBES, lane_y(index) + LANE_WIDTH_CUBES, 0),
        time_position: @ground.project(row.end_x + LABEL_GAP_CUBES, lane_y(index) + LANE_WIDTH_CUBES, 0)
      )
    end
  end

  def view_box = @rows.map(&:bounds).reduce(@ground.bounds, :union).grow(**LABEL_ROOM_PX)

  private

  def lane_y(index) = index * LANE_PITCH_CUBES

  def cube_lengths(lane)
    ends = lane.done_at_ms.map { (it.to_f / MS_PER_CUBE).round }
    ends.zip([0] + ends).map { |finish, start| finish - start }
  end

  def lay_ground
    (-GROUND_MARGIN_CUBES...@rows.map(&:end_x).max + GROUND_MARGIN_CUBES).to_a
      .product((-GROUND_MARGIN_CUBES...lane_y(lanes.size - 1) + LANE_WIDTH_CUBES + GROUND_MARGIN_CUBES).to_a)
      .each { |x, y| @ground.add(x, y, VoxelScene::GROUND_LEVEL, :ground) }
  end
end
