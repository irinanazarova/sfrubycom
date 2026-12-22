require "open3"

class AstroData
  Error = Class.new(StandardError)

  Image = Data.define(:io, :filename)

  EXPORT_SCRIPT = Rails.root.join("script/astro-export.mjs")
  SVG_RASTER_SCALE = 4
  BUN = Rails.root.join("bin/bun")

  attr_reader :root

  def initialize(root:)
    @root = Pathname(root)
  end

  def read(file, export:)
    json, error, status = Open3.capture3(BUN.to_s, EXPORT_SCRIPT.to_s, root.join(file).to_s, export)
    raise Error, "#{file}: #{error.strip}" unless status.success?

    JSON.parse(json)
  end

  def source(file) = root.join(file).read

  def public_file(path) = root.join("public", path.delete_prefix("/"))

  def public_image(path)
    file = public_file(path)
    return unless file.exist?
    return Image.new(io: file.open, filename: file.basename.to_s) unless file.extname == ".svg"

    png = Tempfile.new(["image", ".png"])
    system("vips", "copy", "#{file}[scale=#{SVG_RASTER_SCALE}]", png.path, exception: true)
    Image.new(io: png, filename: "#{file.basename(".svg")}.png")
  end
end
