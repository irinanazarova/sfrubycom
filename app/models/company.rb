class Company < ApplicationRecord
  include Revisable
  include Sluggable

  UNICORN_VALUATION_USD = 1_000_000_000
  FUNDING_STAGES = %w[pre_seed seed series_a series_b series_c_plus bootstrapped public acquired pe_owned].freeze
  GROWTH_STAGES = %w[seed early growth large].freeze
  LOGO_SHAPES = %w[wide tall].freeze
  LOGO_CARD_MAX_SIZE_PX = [480, 224].freeze

  has_one_attached :logo do |logo|
    logo.variant :card, resize_to_limit: LOGO_CARD_MAX_SIZE_PX, format: :webp, process: :later
  end
  has_one_attached :logo_on_dark do |logo|
    logo.variant :card, resize_to_limit: LOGO_CARD_MAX_SIZE_PX, format: :webp, process: :later
  end

  has_many :aliases, class_name: "Company::Alias", dependent: :delete_all
  has_one :host_profile, dependent: :destroy
  has_many :hosted_events, class_name: "Event", foreign_key: :host_company_id, dependent: :nullify, inverse_of: :host_company
  has_many :demo_talks, class_name: "Talk", dependent: :nullify
  has_many :presented_videos, class_name: "Video", foreign_key: :presenter_company_id, dependent: :nullify, inverse_of: :presenter_company
  has_many :talk_speakers, class_name: "Talk::Speaker", dependent: :nullify
  has_many :open_source_projects, -> { order(:position) }, dependent: :delete_all, inverse_of: :company
  has_many :sponsorships, dependent: :delete_all
  has_many :jobs, dependent: :destroy
  has_many :introductions, dependent: :destroy
  has_many :candidates, -> { in_cabinet }, class_name: "Introduction", inverse_of: :company
  has_many :domains, class_name: "Company::Domain", dependent: :delete_all, inverse_of: :company
  has_many :recruiters, dependent: :delete_all
  has_many :invitations, dependent: :delete_all
  has_many :job_boards, dependent: :nullify
  has_many :conference_teams, class_name: "Conference::Team", dependent: :destroy
  has_many :news_items, dependent: :nullify
  has_many :listed_jobs, -> { listed.newest_first }, class_name: "Job", inverse_of: :company

  enum :funding_stage, FUNDING_STAGES.index_with(&:itself), prefix: true, validate: {allow_nil: true}
  enum :growth_stage, GROWTH_STAGES.index_with(&:itself), prefix: true, validate: {allow_nil: true}
  enum :logo_shape, LOGO_SHAPES.index_with(&:itself), prefix: :logo, validate: {allow_nil: true}

  validates :name, presence: true
  validates :url, :funding_url, :valuation_url, :news_url, web_url: true, allow_blank: true
  validates :founded_year, numericality: {only_integer: true, in: 1990..2100}, allow_nil: true
  validates :valuation_usd, numericality: {only_integer: true, greater_than: 0}, allow_nil: true
  validate :logos_resizable

  scope :ruby_products, -> { where(ruby_product: true) }
  scope :hosts, -> { where(id: Event.hosted.select(:host_company_id)) }
  scope :most_hosting_first, -> { joins(:hosted_events).merge(Event.hosted).group(:id).order(Event.arel_table[:id].count.desc, :name) }
  scope :spoke, -> { where(id: Talk::Speaker.select(:company_id)).or(where(id: Talk.select(:company_id))) }
  scope :listed_startups, -> { ruby_products.and(spoke.or(where(startups_on_rails_interview: true))) }
  scope :demos_first, -> { order(Talk.joins(:video_chapter).where(Talk.arel_table[:company_id].eq(arel_table[:id])).arel.exists.desc, :id) }
  scope :job_board_sponsors, -> { where(id: Sponsorship.joins(:sponsor_tier).merge(SponsorTier.job_board).select(:company_id)) }

  def self.industries = where.not(industry: nil).distinct.order(:industry).pluck(:industry)

  def self.identify(name)
    spelling = Company::Alias.normalize_value_for(:name, name.to_s)
    return if spelling.blank?

    Company::Alias.find_by(name: spelling)&.company || find_by(slug: spelling.parameterize) || find_by("lower(name) = lower(?)", name.squish)
  end

  def self.identify_or_create!(name)
    identify(name) || create!(
      name: name.sub(Company::Alias::LEGAL_SUFFIX, ""),
      slug: Company::Alias.normalize_value_for(:name, name).parameterize
    )
  end

  def fill_in!(**facts)
    with_lock { update!(facts.compact_blank.reject { |fact, _| self[fact].present? }) }
  end

  def owns_address?(email) = URI::MailTo::EMAIL_REGEXP.match?(email) && domains.map(&:domain).include?(email.split("@").last)

  def owns_posting_url?(url)
    if (board = JobBoard.locate(url))
      owner = JobBoard.find_by(kind: board.kind, org: board.org)&.company
      return owner.nil? || owner == self
    end

    host = URI(url.to_s).host.to_s.downcase
    domains.any? { host == it.domain || host.end_with?(".#{it.domain}") }
  rescue URI::InvalidURIError
    false
  end

  def cabinet_open? = recruiters.includes(:user).any?(&:active?)

  def hiring? = listed_jobs.any?

  def unicorn? = valuation_usd.to_i >= UNICORN_VALUATION_USD

  def demo_video = demo_talks.filter_map { it.video_chapter&.video }.first

  def demo? = demo_video.present?

  def funding_raised? = funding.to_s.start_with?("$")

  private

  def logos_resizable
    {logo:, logo_on_dark:}.each { |name, file| errors.add(name, :not_resizable) if file.attached? && !file.variable? }
  end
end
