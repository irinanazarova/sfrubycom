class Astro::JobComments::ListingSection
  Company = Data.define(:name, :context, :details)
  Role = Data.define(:title, :details)

  COMPANY_LINE = /\A {2}(?<text>\S.*)\z/
  ROLE_LINE = /\A {4}(?<text>\S.*)\z/
  COMPANY_AND_CONTEXT = /\A(?<name>[^(]+?)\s*(?:\((?<context>.*)\))?\z/
  PART_SEPARATOR = " — "
  SUBHEADING_END = ":"
  DESCRIPTION_SEPARATOR = "; "

  HELD_REASON = "Waits until the company sponsors or hosts"
  OUT_OF_SCOPE_REASON = "Outside the board's scope"

  def initialize(status:)
    @status = status
    @entries = []
  end

  def read(lines)
    lines.each { read_line(it) }
    @entries
  end

  private

  attr_reader :status

  def read_line(line)
    if (role_line = ROLE_LINE.match(line))
      read_role(role_line[:text]) if @company
    elsif (company_line = COMPANY_LINE.match(line))
      start_company(company_line[:text])
    elsif line.present?
      start_subheading(line)
    end
  end

  def read_role(text)
    return read_url(text) if WebUrlValidator::FORMAT.match?(text)

    title, *details = text.split(PART_SEPARATOR)
    url = details.pop if WebUrlValidator::FORMAT.match?(details.last.to_s)
    url ? add(title, details, url) : @role = Role.new(title:, details:)
  end

  def read_url(url)
    @role ? add(@role.title, @role.details, url) : add_role_named_on_company_line(url)
    @role = nil
  end

  def add_role_named_on_company_line(url) = add(@company.details, [], url, company_details: nil)

  def start_company(text)
    name_and_context, *details = text.split(PART_SEPARATOR)
    match = COMPANY_AND_CONTEXT.match(name_and_context)
    @company = Company.new(name: match[:name], context: match[:context], details: details.join(PART_SEPARATOR).presence)
    @role = nil
  end

  def start_subheading(line)
    @subheading = line.delete_suffix(SUBHEADING_END)
    @company = @role = nil
  end

  def add(title, details, url, company_details: @company.details)
    @entries << Astro::JobComments::Entry.new(status:, title:, company_name: @company.name, url:, reason:,
      description: [company_details, *details].compact_blank.join(DESCRIPTION_SEPARATOR).presence)
  end

  def reason
    return @company.context || HELD_REASON if status == "held"

    [OUT_OF_SCOPE_REASON, @subheading].compact.join(": ")
  end
end
