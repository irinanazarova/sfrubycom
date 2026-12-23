class Post::Document
  MARKDOWN_OPTIONS = {
    parse: {smart: true},
    extension: {autolink: true, strikethrough: true, table: true, tagfilter: true}
  }.freeze
  SECTION_HEADING_LEVEL = 2
  STATS_FENCE = "stats"
  RELATIVE_URL = %r{\A/(?!/)}
  IMAGE_URL = %r{\A(?:https?://|/(?!/))}
  LINE_BREAKS = %i[softbreak linebreak].freeze
  TEXT_NODES = %i[text code].freeze

  Section = Data.define(:title, :blocks) do
    def anchor = title&.parameterize
  end

  def initialize(markdown)
    @markdown = markdown.to_s
  end

  def sections
    @sections ||= root.each.slice_before { section_heading?(it) }.map do |nodes|
      heading = nodes.shift if section_heading?(nodes.first)
      Section.new(title: heading && text_of(heading), blocks: join_neighbors(nodes.map { block_for(it) }))
    end
  end

  def blocks = sections.flat_map(&:blocks)

  def repository_names
    @repository_names ||= links.filter_map { GithubUrl.repository_name(it.url) }.uniq(&:downcase)
  end

  def repository_names_without_card
    names_with_card = blocks.grep(Post::Block::Repositories).flat_map(&:names).to_set(&:downcase)
    repository_names.reject { names_with_card.include?(it.downcase) }
  end

  def clips = blocks.grep(Post::Block::Clips).flat_map(&:clips)

  def first_clip_of_video?(clip) = clips.find { it.youtube_id == clip.youtube_id }.equal?(clip)

  def cover_url = cover_photo&.url || clips.first&.thumbnail_url

  def video_cover? = cover_photo.nil? && clips.any?

  def to_html(base_url:)
    copy = parse
    copy.walk { it.url = base_url.chomp("/") + it.url if RELATIVE_URL.match?(url_of(it)) }
    copy.to_html(options: MARKDOWN_OPTIONS)
  end

  private

  attr_reader :markdown

  def cover_photo = blocks.grep(Post::Block::Photos).first&.photos&.first

  def root = @root ||= parse

  def parse = Commonmarker.parse(markdown, options: MARKDOWN_OPTIONS)

  def section_heading?(node) = node.type == :heading && node.header_level == SECTION_HEADING_LEVEL

  def block_for(node)
    case node.type
    when :paragraph then media_in(node) || prose(node)
    when :code_block then (node.fence_info == STATS_FENCE) ? Post::Block::Stats.parse(node.string_content) : prose(node)
    else prose(node)
    end
  end

  def prose(node) = Post::Block::Prose.new(html: node.to_html(options: MARKDOWN_OPTIONS))

  def media_in(paragraph)
    elements = paragraph.each.reject { LINE_BREAKS.include?(it.type) }
    return photos(elements) if elements.all? { it.type == :image && IMAGE_URL.match?(it.url) }
    return unless elements.all? { it.type == :link }

    repositories(elements) || clips_from(elements)
  end

  def photos(images)
    Post::Block::Photos.new(photos: images.map { Post::Block::Photo.new(url: it.url, alt: text_of(it)) })
  end

  def repositories(links)
    names = links.map { GithubUrl.repository_name(it.url) }
    Post::Block::Repositories.new(names:) if names.all?
  end

  def clips_from(links)
    clips = links.map { |link| Post::Block::Clip.from_url(link.url, caption: text_of(link)) }
    Post::Block::Clips.new(clips:) if clips.all?
  end

  def join_neighbors(blocks) = blocks.chunk_while { |block, next_block| block.instance_of?(next_block.class) }.map { it.reduce(:+) }

  def url_of(node) = %i[link image].include?(node.type) ? node.url : ""

  def links = root.walk.select { it.type == :link }

  def text_of(node) = node.walk.select { TEXT_NODES.include?(it.type) }.map(&:string_content).join
end
