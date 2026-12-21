class Astro::JobComments
  Entry = Data.define(:status, :slug, :title, :company_name, :listing_attributes, :url, :posted_on, :description, :reason, :archived_on) do
    def initialize(slug: nil, listing_attributes: {}, posted_on: nil, description: nil, archived_on: nil, **) = super

    def held? = status == "held"

    def slug_base = [title, company_name].compact.join(" ").parameterize
  end

  JOBS_OBJECT = /^export const jobs = \{\n(.*?)^\};/m
  BLOCK_COMMENT = %r{/\*(.*?)\*/}m
  LINE_COMMENT = %r{\A\s*// ?(.*)\z}
  BLOCK_LINE_MARGIN = /\A\s*\*(?: |\z)/
  PARAGRAPH_BREAK = ""

  SECTIONS = {"PENDING SPONSORSHIP" => :held, "OUT OF ICP SCOPE" => :out_of_scope, "ARCHIVED" => :archived}.freeze

  def initialize(source)
    @source = source
  end

  def entries
    lines_by_section(source[JOBS_OBJECT, 1].to_s).flat_map { |section, lines| section_reader(section).read(lines) }
  end

  private

  attr_reader :source

  def section_reader(section)
    case section
    when :held then ListingSection.new(status: "held")
    when :out_of_scope then ListingSection.new(status: "archived")
    when :archived then ArchiveSection.new
    end
  end

  def lines_by_section(body)
    section = nil
    sectioned = regions(body).filter_map do |region|
      section = section_marked_in(region) || section
      [section, region] if section
    end
    sectioned.chunk(&:first).map { |section, pairs| [section, pairs.flat_map { |_, region| region.lines.map(&:chomp) << PARAGRAPH_BREAK }] }
  end

  def section_marked_in(region) = SECTIONS.find { |marker, _| region.include?(marker) }&.last

  def regions(body)
    body.split(BLOCK_COMMENT).each_slice(2).flat_map do |code, block_comment|
      [*line_comment_runs(code), (without_margin(block_comment) if block_comment)].compact
    end
  end

  def line_comment_runs(code)
    code.lines.map { it.chomp[LINE_COMMENT, 1] }
      .slice_when { |line, next_line| line.nil? != next_line.nil? }
      .filter_map { |run| run.join("\n") if run.first }
  end

  def without_margin(block_comment) = block_comment.lines.map { it.chomp.sub(BLOCK_LINE_MARGIN, "") }.join("\n")
end
