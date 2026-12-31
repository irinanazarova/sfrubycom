class VoxelJit
  CUBE_SIZE_PX = 16
  COLUMNS = 4
  ROW_PITCH_CUBES = 2
  INTERPRETED_TIMER_CUBES = 9
  COMPILED_CALL_SPEEDUP = 3
  COMPILED_TIMER_CUBES = INTERPRETED_TIMER_CUBES / COMPILED_CALL_SPEEDUP
  TIMER_LABEL_OFFSET_CUBES = 2.6
  TIMER_LABEL_FONT_PX = 8
  MARGIN_PX = {left: 16, right: 16, top: 16, bottom: 40}.freeze

  attr_reader :blocks_count

  def initialize(blocks_count:)
    @blocks_count = blocks_count
    @block_rows = blocks_count.fdiv(COLUMNS).ceil.times.map do |row|
      VoxelRow.new([1] * [blocks_count - row * COLUMNS, COLUMNS].min, cube_size_px: CUBE_SIZE_PX, material: :block, gap: 1, y: row * ROW_PITCH_CUBES)
    end
    @interpreted_timer = timer(INTERPRETED_TIMER_CUBES)
    @compiled_timer = timer(COMPILED_TIMER_CUBES)
  end

  def block_faces = @block_rows.flat_map(&:blocks)

  def interpreted_timer_faces = @interpreted_timer.blocks.flatten

  def compiled_timer_faces = @compiled_timer.blocks.flatten

  def timer_label_position = @interpreted_timer.scenes.first.project(0, timer_y + TIMER_LABEL_OFFSET_CUBES, 0)

  def view_box = @block_rows.map(&:bounds).reduce(@interpreted_timer.bounds, :union).grow(**MARGIN_PX)

  private

  def timer(cubes) = VoxelRow.new([cubes], cube_size_px: CUBE_SIZE_PX, material: :ruby, y: timer_y)

  def timer_y = (@block_rows.size + 1) * ROW_PITCH_CUBES
end
