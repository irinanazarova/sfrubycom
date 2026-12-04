require "open3"

class AstroData
  Error = Class.new(StandardError)

  EXPORT_SCRIPT = Rails.root.join("script/astro-export.mjs")
  BUN = Rails.root.join("bin/bun")

  attr_reader :root

  def initialize(root: Rails.root.join(".."))
    @root = Pathname(root)
  end

  def read(file, export:)
    json, error, status = Open3.capture3(BUN.to_s, EXPORT_SCRIPT.to_s, root.join(file).to_s, export)
    raise Error, "#{file}: #{error.strip}" unless status.success?

    JSON.parse(json)
  end

  def public_file(path) = root.join("public", path.delete_prefix("/"))
end
