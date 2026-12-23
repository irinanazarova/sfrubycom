class Job < ApplicationRecord
  include Revisable
  include SlugNumberable

  STATUSES = %w[pending_review held live archived].freeze
  STATUS_DETAILS_CLEARED = {hold_reason: nil, archived_at: nil, archive_reason: nil, replaced_by: nil, gone_from_board_at: nil}.freeze
  WORK_TYPES = %w[remote hybrid onsite].freeze
  GEOS = %w[sf-bay california remote-us].freeze
  LEVELS = %w[entry mid senior staff manager].freeze
  EMPLOYMENT_TYPES = ["Full-time", "Part-time", "Contract", "Internship"].freeze
  GREENHOUSE_POSTING_ID = %r{(?:[?&]gh_jid=|greenhouse\.io/[^/]+/jobs/)(\d+)}i
  UUID = /\h{8}(?:-\h{4}){3}-\h{12}/
  TRACKING_PARAM = /\A(?:utm_\w+|ref|source|src|gh_src|lever-source)(?:=|\z)/
  RUBY_REQUIREMENTS = %w[required strongly_preferred].freeze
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
  WORK_TYPE_PATTERNS = {"hybrid" => /hybrid/, "onsite" => /in-person|on-site|onsite/, "remote" => /remote/}.freeze
  GEO_WHEN_UNSTATED = "sf-bay"

  MANAGER_TITLE = /\bhead of\b|\bmanager\b|\bdirector\b|\bvp\b|\bvice president\b|\bcto\b/
  STAFF_TITLE = /principal|staff/
  SENIOR_TITLE = /senior|sr\.|founding|lead/
  ENTRY_TITLE = /\bjunior\b|\bjr\.?\b|\bearly[ -]career\b|\bentry[ -]level\b|\bnew[ -]grad(uate)?\b|\brecent[ -]grad(uate)?\b|\bapprentice\b|\bintern\b|\bengineer i\b|\bswe i\b/

  SALARY_FIGURE = /\d/
  SALARY_AMOUNT = /\$\s*([\d.]+)\s*([km])?/i
  OPEN_ENDED_SALARY = /\bfrom\b|\+|\band up\b|\bor more\b/i
  USD_PER_SALARY_UNIT = {"k" => 1_000, "m" => 1_000_000}.freeze
  SMALLEST_BARE_SALARY_USD = 1_000

  belongs_to :company, optional: true
  belongs_to :replaced_by, class_name: "Job", optional: true
  has_many :replaced_jobs, class_name: "Job", foreign_key: :replaced_by_id, inverse_of: :replaced_by, dependent: :nullify

  has_many :introductions, dependent: :nullify
  has_many :marks, class_name: "JobMark", dependent: :delete_all, inverse_of: :job

  enum :status, STATUSES.index_with(&:itself), default: "pending_review", validate: true

  enum :ruby_requirement, RUBY_REQUIREMENTS.index_with(&:itself), prefix: :ruby, validate: {allow_nil: true}

  include Reviewable
  include Trackable

  validates :slug, :url, presence: true
  validates :slug, uniqueness: true
  validates :company, :title, presence: true, unless: :archived?
  validates :location, :employment_type, :description, :posted_on, presence: true, if: :live?
  validates :hold_reason, presence: true, if: :held?
  validates :archive_reason, presence: true, if: :archived?
  validate :replaced_by_another_live_job, if: -> { replaced_by && will_save_change_to_replaced_by_id? }
  validates :url, web_url: true
  validate :chips_known

  scope :gone_from_board, -> { where.not(gone_from_board_at: nil) }
  scope :listed, -> { live.where(gone_from_board_at: nil) }
  scope :ever_live, -> { where.not(live_at: nil) }
  scope :turned_live_between, ->(after, up_to) { where(arel_table[:live_at].gt(after)).where(live_at: ..up_to) }
  scope :of_posting, ->(url) { where(id: select(:id, :url, :board_posting_id).filter { it.of_posting?(url) }) }
  scope :newest_first, -> { order(posted_on: :desc, id: :asc) }

  before_save(if: :turning_live?) { self.live_at = Time.current }

  def self.posting_address(url)
    page, fragment = url.to_s.downcase.split("#", 2)
    address, query = page.to_s.split("?", 2)
    identifying_params = query.to_s.split("&").grep_v(TRACKING_PARAM).sort
    [address.to_s.sub(%r{\Ahttps?://(?:www\.)?}, "").chomp("/"), *identifying_params, *fragment].join("?")
  end

  def self.posting_id(url) = url.to_s[GREENHOUSE_POSTING_ID, 1] || url.to_s.downcase[UUID]

  def of_posting?(other_url)
    other_id = self.class.posting_id(other_url)
    return true if other_id && [board_posting_id, self.class.posting_id(url)].include?(other_id)

    self.class.posting_address(url) == self.class.posting_address(other_url)
  end

  def self.chip_kind(chip) = CHIP_KINDS.find { |_, chips| chips.include?(chip) }&.first

  def to_param = slug

  def listed? = live? && gone_from_board_at.nil?

  def approve(posted_on_if_blank: Date.current) = change_status("live", posted_on: posted_on || posted_on_if_blank)

  def hold(reason:) = change_status("held", hold_reason: reason)

  def archive(reason:, replaced_by: nil, at: Time.current) = change_status("archived", archive_reason: reason, replaced_by:, archived_at: at)

  def assign_status(status, **details)
    assign_attributes(status:, **STATUS_DETAILS_CLEARED, **details)
    self
  end

  def record_posting_presence!(found:, at:) = update_columns(gone_from_board_at: (gone_from_board_at || at unless found))

  def approve!(...) = approve(...) || raise(ActiveRecord::RecordInvalid, self)

  def hold!(...) = hold(...) || raise(ActiveRecord::RecordInvalid, self)

  def archive!(...) = archive(...) || raise(ActiveRecord::RecordInvalid, self)

  def entry_level? = entry_level.nil? ? title_level == "entry" : entry_level

  def level
    return "entry" if entry_level?

    (title_level == "entry") ? "mid" : title_level
  end

  def work_types
    named = WORK_TYPE_PATTERNS.select { |_, pattern| pattern.match?(place) }.keys
    office_implied = named.empty? || (named == ["remote"] && CITY.match?(place))
    office_implied ? [*named, "onsite"] : named
  end

  def geos
    named = [california_region, ("remote-us" if place.include?("remote"))].compact
    return named if named.any? || OTHER_CITY.match?(place)

    [GEO_WHEN_UNSTATED]
  end

  def disclosed_salary? = SALARY_FIGURE.match?(salary.to_s)

  def salary_ceiling_usd
    amounts = salary.to_s.scan(SALARY_AMOUNT).map { |number, unit| salary_usd(BigDecimal(number), unit) }
    return if amounts.empty?

    (amounts.one? && OPEN_ENDED_SALARY.match?(salary)) ? Float::INFINITY : amounts.max
  end

  def ordered_chips = chips.sort_by.with_index { |chip, index| [CHIP_KINDS.keys.index(self.class.chip_kind(chip)), index] }

  private

  def turning_live? = will_save_change_to_status?(to: "live")

  def place = location.downcase

  def california_region
    case place
    when BAY_AREA then "sf-bay"
    when CALIFORNIA then "california"
    end
  end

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

  def change_status(status, **details) = assign_status(status, **details) && save

  def replaced_by_another_live_job
    errors.add(:replaced_by, :not_another_live_job) unless replaced_by.live? && replaced_by != self
  end

  def chips_known
    unknown = chips.to_a - CHIPS
    errors.add(:chips, :inclusion, value: unknown.join(", ")) if unknown.any?
  end
end
