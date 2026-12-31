class VoxelScene
  AXIS_ANGLE_DEGREES = 30
  AXIS_COS = Math.cos(AXIS_ANGLE_DEGREES * Math::PI / 180)
  GROUND_LEVEL = -1
  EDGE_STROKE_WIDTH = 0.5
  GLASS_DASH_PATTERN = "6 5"

  Face = Data.define(:material, :side, :corners, :base_height) do
    def initialize(material:, side:, corners:, base_height: nil) = super

    def points = svg_points(corners)

    def bottom_edge = corners.last(2)

    def bottom_edge_points = svg_points(bottom_edge)

    private

    def svg_points(points) = points.map { |x, y| "#{x.round(1)},#{y.round(1)}" }.join(" ")
  end

  Box = Data.define(:x, :y, :width, :height) do
    def grow(left: 0, right: 0, top: 0, bottom: 0) = with(x: x - left, y: y - top, width: width + left + right, height: height + top + bottom)

    def union(other)
      left, top = [x, other.x].min, [y, other.y].min
      right, bottom = [x + width, other.x + other.width].max, [y + height, other.y + other.height].max
      Box.new(x: left, y: top, width: right - left, height: bottom - top)
    end

    def to_svg = [x, y, width, height].map { it.round(1) }.join(" ")
  end

  attr_reader :cube_size_px

  def initialize(cube_size_px:)
    @cube_size_px = cube_size_px
    @cubes = {}
  end

  def add(x, y, z, material)
    @cubes[[x, y, z]] = material
    self
  end

  def project(x, y, z) = [(x - y) * AXIS_COS * cube_size_px, (x + y) * cube_size_px / 2.0 - z * cube_size_px]

  def faces(heights: nil)
    @cubes.keys
      .select { |(_, _, z)| heights.nil? || heights.cover?(z) }
      .sort_by { |(x, y, z)| [x + y + z, z] }
      .flat_map { |cube| visible_faces(*cube) }
  end

  def bounds
    xs, ys = @cubes.keys.flat_map { |(x, y, z)| corners_of(x, y, z) }.transpose
    Box.new(x: xs.min, y: ys.min, width: xs.max - xs.min, height: ys.max - ys.min)
  end

  private

  def visible_faces(x, y, z)
    material = @cubes[[x, y, z]]
    {
      top: [[x, y, z + 1], [[x, y, z + 1], [x + 1, y, z + 1], [x + 1, y + 1, z + 1], [x, y + 1, z + 1]]],
      left: [[x, y + 1, z], [[x, y + 1, z + 1], [x + 1, y + 1, z + 1], [x + 1, y + 1, z], [x, y + 1, z]]],
      right: [[x + 1, y, z], [[x + 1, y, z + 1], [x + 1, y + 1, z + 1], [x + 1, y + 1, z], [x + 1, y, z]]]
    }.filter_map do |side, (neighbor, corners)|
      Face.new(material:, side:, corners: corners.map { project(*it) }, base_height: z) unless @cubes.key?(neighbor)
    end
  end

  def corners_of(x, y, z) = [0, 1].product([0, 1], [0, 1]).map { |dx, dy, dz| project(x + dx, y + dy, z + dz) }
end
