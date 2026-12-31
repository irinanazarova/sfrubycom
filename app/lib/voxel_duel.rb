class VoxelDuel
  include VoxelTiePlane

  Tower = Data.define(:name, :figure, :value, :material, :detail) do
    def initialize(name:, figure:, value:, material:, detail: nil) = super
  end
  PlacedTower = Data.define(:tower, :figure_position, :name_position, :detail_position)

  CUBE_SIZE_PX = 14
  CUBES_PER_1X = 7
  TOWER_WIDTH_CUBES = 4
  TOWER_GAP_CUBES = 8
  GROUND_MARGIN_CUBES = 2
  FIGURE_LIFT_PX = 40
  NAME_DROP_PX = 30
  DETAIL_DROP_PX = 22
  DELTA_GAP_PX = 14
  FIGURE_FONT_PX = 20
  NAME_FONT_PX = 16
  DETAIL_FONT_PX = 13
  DELTA_FONT_PX = 30
  LABEL_ROOM_PX = {left: 120, right: 130, top: 80, bottom: 56}.freeze

  attr_reader :challenger, :baseline, :towers, :scene

  def initialize(baseline, challenger)
    @baseline = baseline
    @challenger = challenger
    @towers = [challenger, baseline]
    @scene = VoxelScene.new(cube_size_px: CUBE_SIZE_PX)
    lay_ground
    towers.each_with_index { |tower, index| raise_tower(tower_x(index), tower.value, tower.material) }
  end

  def cubes_per_1x = CUBES_PER_1X

  def placed_towers
    towers.each_with_index.map do |tower, index|
      figure_x, figure_y = scene.project(tower_x(index), 0, cubes_high(tower.value))
      name_x, name_y = scene.project(tower_x(index) + TOWER_WIDTH_CUBES, TOWER_WIDTH_CUBES, VoxelScene::GROUND_LEVEL)
      PlacedTower.new(tower:, figure_position: [figure_x, figure_y - FIGURE_LIFT_PX], name_position: [name_x, name_y + NAME_DROP_PX], detail_position: [name_x, name_y + NAME_DROP_PX + DETAIL_DROP_PX])
    end
  end

  def delta_position
    x, y = scene.project(tower_x(0), TOWER_WIDTH_CUBES, (CUBES_PER_1X + cubes_high(challenger.value)) / 2.0)
    [x - DELTA_GAP_PX, y]
  end

  def view_box = scene.bounds.grow(**LABEL_ROOM_PX)

  private

  def tower_x(index) = index * (TOWER_WIDTH_CUBES + TOWER_GAP_CUBES)

  def tower_width = TOWER_WIDTH_CUBES

  def ground_start = -GROUND_MARGIN_CUBES

  def ground_end = tower_x(towers.size - 1) + TOWER_WIDTH_CUBES + GROUND_MARGIN_CUBES

  def ground_back = -GROUND_MARGIN_CUBES

  def ground_front = TOWER_WIDTH_CUBES + GROUND_MARGIN_CUBES
end
