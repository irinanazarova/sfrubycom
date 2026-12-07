class Job < ApplicationRecord
  WORK_TYPES = %w[remote hybrid onsite].freeze
  GEOS = %w[sf-bay california remote-us].freeze
  LEVELS = %w[entry mid senior staff manager].freeze
  CHIP_KINDS = {
    "focus" => ["Fullstack", "Backend", "Frontend", "Platform", "Infra", "DevOps", "Data", "AI/ML", "Security", "Payments", "Product Eng", "Mobile"],
    "stack" => ["Hotwire", "ViewComponent", "Packwerk", "Sidekiq", "React", "React Native", "Vue", "Next.js", "TypeScript", "GraphQL",
      "PostgreSQL", "MySQL", "ClickHouse", "Kafka", "Terraform", "Go", "Roda"],
    "signal" => ["Polyglot", "Founding role", "AI-native", "Mentorship", "High compliance", "Open source", "Profitable", "Public benefit"]
  }.freeze
  CHIPS = CHIP_KINDS.values.flatten.freeze

  BAY_AREA = /san francisco|bay area|oakland|east bay|emeryville|berkeley|san mateo|palo alto|mountain view|redwood city|sunnyvale|san jose|menlo park|fremont/
  CALIFORNIA = /los angeles|santa monica|irvine|san diego|fresno|sacramento|santa barbara|newport beach|rocklin|el segundo|orange county/
  OTHER_CITY = /new york|nyc|denver|chicago|seattle|austin|boston|portland|post falls|grand rapids/
  CITY = Regexp.union(BAY_AREA, CALIFORNIA, OTHER_CITY)
  ONSITE = /in-person|on-site|onsite/

  MANAGER_TITLE = /\bhead of\b|\bmanager\b|\bdirector\b|\bvp\b|\bvice president\b|\bcto\b/
  STAFF_TITLE = /principal|staff/
  SENIOR_TITLE = /senior|sr\.|founding|lead/
  ENTRY_TITLE = /\bjunior\b|\bjr\.?\b|\bearly[ -]career\b|\bentry[ -]level\b|\bnew[ -]grad(uate)?\b|\brecent[ -]grad(uate)?\b|\bapprentice\b|\bintern\b|\bengineer i\b|\bswe i\b/

  SALARY_AMOUNT = /\$\s*([\d.]+)\s*([km])?/i
  OPEN_ENDED_SALARY = /\bfrom\b|\+|\band up\b|\bor more\b/i
  USD_PER_SALARY_UNIT = {"k" => 1_000, "m" => 1_000_000}.freeze
  SMALLEST_BARE_SALARY_USD = 1_000

  belongs_to :company

  validates :slug, :title, :location, :employment_type, :description, :url, :posted_on, presence: true
  validates :slug, uniqueness: true
  validates :url, format: {with: %r{\Ahttps?://\S+\z}}
  validate :chips_known

  scope :newest_first, -> { order(posted_on: :desc, id: :asc) }

  def self.chip_kind(chip) = CHIP_KINDS.find { |_, chips| chips.include?(chip) }&.first

  def to_param = slug

  def entry_level? = entry_level.nil? ? title_level == "entry" : entry_level

  def level
    return "entry" if entry_level?

    (title_level == "entry") ? "mid" : title_level
  end

  def work_types
    place = location.downcase
    types = []
    types << "hybrid" if place.include?("hybrid")
    types << "onsite" if ONSITE.match?(place)
    types << "remote" if place.include?("remote")
    types << "onsite" if types.empty? || (CITY.match?(place) && types == ["remote"])
    types.uniq
  end

  def geos
    place = location.downcase
    regions = []
    if BAY_AREA.match?(place) then regions << "sf-bay"
    elsif CALIFORNIA.match?(place) then regions << "california"
    end
    regions << "remote-us" if place.include?("remote")
    regions.presence || (OTHER_CITY.match?(place) ? [] : ["sf-bay"])
  end

  def salary_ceiling_usd
    amounts = salary.to_s.scan(SALARY_AMOUNT).map { |number, unit| salary_usd(BigDecimal(number), unit) }
    return if amounts.empty?

    (amounts.one? && OPEN_ENDED_SALARY.match?(salary)) ? Float::INFINITY : amounts.max
  end

  def ordered_chips = chips.sort_by.with_index { |chip, index| [CHIP_KINDS.keys.index(self.class.chip_kind(chip)), index] }

  private

  def title_level
    case title.downcase
    when MANAGER_TITLE then "manager"
    when STAFF_TITLE then "staff"
    when SENIOR_TITLE then "senior"
    when ENTRY_TITLE then "entry"
    else "mid"
    end
  end

  def salary_usd(number, unit)
    return number * USD_PER_SALARY_UNIT.fetch(unit.downcase) if unit

    (number < SMALLEST_BARE_SALARY_USD) ? number * USD_PER_SALARY_UNIT.fetch("k") : number
  end

  def chips_known
    unknown = chips.to_a - CHIPS
    errors.add(:chips, :inclusion, value: unknown.join(", ")) if unknown.any?
  end
end
