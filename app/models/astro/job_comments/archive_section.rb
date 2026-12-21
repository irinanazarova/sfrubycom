class Astro::JobComments::ArchiveSection
  SlugNote = Data.define(:slug, :company, :reason)

  SINGLE_LINE_OBJECT = /\A\s*"(?<slug>[a-z0-9-]+)":\s*\{(?<attributes>.*)\},?\s*\z/
  OBJECT_START = /\A\s*"(?<slug>[a-z0-9-]+)":\s*\{\s*\z/
  OBJECT_END = /\A\s*\},?\s*\z/
  NOTE_ATTRIBUTES_LINE = /\A\s*url:\s*"/
  SLUG_NOTE = /\A(?<slug>[a-z0-9]+(?:-[a-z0-9]+)+): (?<company>.+?) - (?<reason>.+)\z/
  AUDIT_HEADING = /\A\s*[─-]{2,}\s*(?<date>.+?)\s+audit\b/
  PROSE_COMPANY = /\A(?<name>[A-Z0-9][^—(]*?)\s*(?:\([^)]*\))?\s*— /
  JS_ATTRIBUTE = /(\w+):\s*("(?:[^"\\]|\\.)*"|\[[^\]]*\]|true|false)/

  CLOSED_REASON = "The posting closed"

  def initialize
    @entries = []
    @paragraph = []
  end

  def read(lines)
    lines.each { read_line(it) }
    @entries
  end

  private

  def read_line(line)
    return read_object_line(line) if @object_slug

    if (match = SINGLE_LINE_OBJECT.match(line))
      add(match[:slug], attributes_in(match[:attributes]))
    elsif (match = OBJECT_START.match(line))
      @object_slug, @object_lines = match[:slug], []
    elsif NOTE_ATTRIBUTES_LINE.match?(line)
      add(@note.slug, attributes_in(line)) if @note
    elsif (match = SLUG_NOTE.match(line))
      @note = SlugNote.new(**match.named_captures.symbolize_keys)
    elsif (match = AUDIT_HEADING.match(line))
      @audit_on = date_in(match[:date])
    elsif line.blank?
      end_paragraph
    else
      continue_paragraph(line)
    end
  end

  def read_object_line(line)
    return @object_lines << line unless OBJECT_END.match?(line)

    add(@object_slug, attributes_in(@object_lines.join(" ")))
    @object_slug = @object_lines = nil
  end

  def continue_paragraph(line)
    @paragraph_company = line[PROSE_COMPANY, :name] if @paragraph.empty?
    @paragraph << line
  end

  def end_paragraph
    @paragraph = []
    @note = @paragraph_company = nil
  end

  def add(slug, attributes)
    @entries << Astro::JobComments::Entry.new(status: "archived", slug:, title: attributes["title"],
      company_name: attributes["companyName"] || @note&.company || @paragraph_company, listing_attributes: attributes,
      url: attributes["url"], posted_on: attributes["postedDate"], description: attributes["description"],
      reason: @note&.reason || @paragraph.join(" ").squish.presence || CLOSED_REASON, archived_on: @audit_on)
  end

  def date_in(text)
    Date.parse(text)
  rescue Date::Error
    nil
  end

  def attributes_in(text) = text.scan(JS_ATTRIBUTE).to_h { |key, value| [key, JSON.parse(value)] }
end
