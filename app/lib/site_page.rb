class SitePage
  ROOT_PATH = "/"
  ROOT_MARKDOWN_PATH = "/index.md"
  MARKDOWN_EXTENSION = ".md"
  SECTIONS = %w[Conference Community].freeze

  Twin = Data.define(:section, :title, :description) do
    def initialize(section:, **)
      raise ArgumentError, "unknown section #{section.inspect}, one of #{SECTIONS.join(", ")}" unless SECTIONS.include?(section)

      super
    end
  end

  attr_reader :path, :twin

  def self.all
    @all ||= YAML.load_file(Rails.root.join("config/site_pages.yml"), symbolize_names: true)
      .map { new(path: it[:path], twin: it[:twin] && Twin.new(**it[:twin])) }
  end

  def self.twinned = all.select(&:twin)

  def self.markdown_path(path) = (path == ROOT_PATH) ? ROOT_MARKDOWN_PATH : "#{path}#{MARKDOWN_EXTENSION}"

  def self.html_path(path) = (path == ROOT_MARKDOWN_PATH) ? ROOT_PATH : path.delete_suffix(MARKDOWN_EXTENSION)

  def initialize(path:, twin: nil)
    @path = path
    @twin = twin
  end

  def markdown_path = self.class.markdown_path(path)
end
