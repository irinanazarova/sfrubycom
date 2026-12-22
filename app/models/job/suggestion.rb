class Job::Suggestion
  include ActiveModel::Model
  include ActiveModel::Attributes
  include ActiveModel::Attributes::Normalization

  DECISIONS = %w[approve hold archive].freeze
  LISTED_DECISIONS = %w[approve hold].freeze
  LISTING_FIELDS = %w[location salary employment_type description chips entry_level].freeze
  MAX_REASON_LENGTH = 200
  MAX_DESCRIPTION_LENGTH = 800
  MAX_LOCATION_LENGTH = 120
  MAX_SALARY_LENGTH = 80
  MAX_CHIPS = 5
  LINK = %r{https?://|www\.}i
  CLOSED_REASON = "The posting closed"

  CHIP_BY_LOWERCASE = Job::CHIPS.index_by(&:downcase).freeze
  EMPLOYMENT_TYPE_BY_LOWERCASE = Job::EMPLOYMENT_TYPES.index_by(&:downcase).freeze
  WITHOUT_EM_DASHES = -> { it.gsub(/\s*—\s*/, ", ").squish }
  IN_VOCABULARY_CASE = ->(vocabulary, word) { vocabulary.fetch(word.to_s.downcase, word) }.curry

  attribute :decision, :string
  attribute :reason, :string
  attribute :location, :string
  attribute :salary, :string
  attribute :employment_type, :string
  attribute :description, :string
  attribute :chips, default: -> { [] }
  attribute :entry_level, :boolean
  attribute :industry, :string

  normalizes :reason, :description, with: WITHOUT_EM_DASHES
  normalizes :employment_type, with: IN_VOCABULARY_CASE[EMPLOYMENT_TYPE_BY_LOWERCASE]
  normalizes :industry, with: ->(name) { Company.industries.find { it.casecmp?(name) } }
  normalizes :chips, with: ->(chips) { Array(chips).map(&IN_VOCABULARY_CASE[CHIP_BY_LOWERCASE]).uniq.first(MAX_CHIPS) }

  validates :decision, inclusion: {in: DECISIONS}
  validates :reason, presence: true, length: {maximum: MAX_REASON_LENGTH}
  with_options if: :listed? do
    validates :description, presence: true, length: {maximum: MAX_DESCRIPTION_LENGTH}, format: {without: LINK}
    validates :employment_type, inclusion: {in: Job::EMPLOYMENT_TYPES}
    validates :chips, inclusion: {in: Job::CHIPS}
    validates :location, presence: true, length: {maximum: MAX_LOCATION_LENGTH}, format: {without: LINK}
    validates :salary, presence: true, length: {maximum: MAX_SALARY_LENGTH}, format: {without: LINK}
    validate :location_in_scope
  end

  def self.closed = new(decision: "archive", reason: CLOSED_REASON)

  def listed? = LISTED_DECISIONS.include?(decision)

  def listing
    return {} unless listed?

    attributes.slice(*LISTING_FIELDS).merge("entry_level" => entry_level.presence)
  end

  private

  def location_in_scope
    errors.add(:location, :inclusion) unless Job::PostingFit.in_scope_location?(location.to_s)
  end
end
