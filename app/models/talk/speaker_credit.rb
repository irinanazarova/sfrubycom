class Talk::SpeakerCredit < Data.define(:name, :company_name)
  SEPARATOR = /\s*(?:,|&|\band\b)\s*(?!(?:[^()]|\([^()]*\))*\))/
  NAME_WITH_COMPANY = /\A(?<name>.+?\S)\s*\((?<company_name>[^()]*(?:\([^()]*\)[^()]*)*)\)\z/

  def self.parse_list(text)
    text.to_s.squish.split(SEPARATOR).compact_blank.map { parse(it) }.uniq { it.name.downcase }
  end

  def self.parse(text)
    match = text.match(NAME_WITH_COMPANY)
    new(name: match ? match[:name] : text, company_name: match && match[:company_name].strip.presence)
  end

  def self.of(speaker) = new(name: speaker.person.name, company_name: speaker.company&.name)

  def to_s = company_name ? "#{name} (#{company_name})" : name

  def sluggable? = [name, company_name && Company::Alias.normalize_value_for(:name, company_name)].compact.all? { it.parameterize.tr("_", "-").match?(Sluggable::SLUG_FORMAT) }
end
