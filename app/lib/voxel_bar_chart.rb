class VoxelBarChart
  include VoxelTiePlane

  Bar = Data.define(:label, :value, :material)
  PlacedBar = Data.define(:bar, :x, :y)

  CUBE_SIZE_PX = 11
  CUBES_PER_1X = 3
  TOWER_WIDTH_CUBES = 2
  TOWER_PITCH_CUBES = 3
  GROUND_MARGIN_CUBES = 2
  LABEL_INSET_X_CUBES = 1.6
  LABEL_INSET_Y_CUBES = 0.4
  TIE_LABEL_OFFSET_PX = {x: 10, y: 4}.freeze
  LABEL_ROOM_PX = {left: 150, right: 190, top: 40, bottom: 90}.freeze
  SERIES_LABEL_LIFT_PX = 14
  NOTE_INSET_PX = 20
  NOTE_LINE_PX = 18
  NOTE_TITLE_FONT_PX = 16
  NOTE_FONT_PX = 12
  TIE_LABEL_FONT_PX = 13
  SERIES_LABEL_FONT_PX = 16
  TOWER_LABEL_FONT_PX = 11

  attr_reader :bars, :scene, :note_count, :cubes_per_1x

  def initialize(bars, note_count: 0, cube_size_px: CUBE_SIZE_PX, cubes_per_1x: CUBES_PER_1X)
    @bars = bars
    @note_count = note_count
    @cubes_per_1x = cubes_per_1x
    @scene = VoxelScene.new(cube_size_px:)
    lay_ground
    bars.each_with_index { |bar, index| raise_tower(index * TOWER_PITCH_CUBES, bar.value, bar.material) }
  end

  def tie_label_position
    x, y = scene.project(ground_end, ground_back, cubes_per_1x)
    [x + TIE_LABEL_OFFSET_PX[:x], y + TIE_LABEL_OFFSET_PX[:y]]
  end

  def placed_bars
    bars.each_with_index.map do |bar, index|
      x, y = scene.project(index * TOWER_PITCH_CUBES + LABEL_INSET_X_CUBES, ground_front - LABEL_INSET_Y_CUBES, 0)
      PlacedBar.new(bar:, x:, y:)
    end
  end

  def view_box
    note_band_px = note_count.zero? ? 0 : NOTE_INSET_PX + NOTE_LINE_PX * note_count
    scene.bounds.grow(**LABEL_ROOM_PX.merge(top: LABEL_ROOM_PX[:top] + note_band_px))
  end

  def series_label_position
    x, y = scene.project(0, 0, cubes_high(bars.first.value))
    [x, y - SERIES_LABEL_LIFT_PX]
  end

  def note_positions
    Array.new(note_count) { |index| [view_box.x + NOTE_INSET_PX, view_box.y + NOTE_INSET_PX + NOTE_LINE_PX * (index + 1)] }
  end

  private

  def tower_width = TOWER_WIDTH_CUBES

  def ground_start = -GROUND_MARGIN_CUBES

  def ground_end = (bars.size - 1) * TOWER_PITCH_CUBES + TOWER_WIDTH_CUBES + cubes_per_1x + GROUND_MARGIN_CUBES

  def ground_back = -GROUND_MARGIN_CUBES

  def ground_front = TOWER_WIDTH_CUBES + cubes_per_1x + GROUND_MARGIN_CUBES
end
