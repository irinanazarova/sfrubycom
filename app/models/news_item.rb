class NewsItem < ApplicationRecord
  include Revisable

  CATEGORIES = %w[funding acquisition product traction community].freeze
  LEAD_MIN_LENGTH = 40
  LEADING_NON_LETTERS = /\A[^A-Za-z]*/
  SEARCHED_COLUMNS = %w[news_items.headline news_items.summary news_items.source companies.name].freeze
  SENTENCE_BREAK = /(?<=[.!?]) (?=[A-Z0-9"“(])/
  ENDS_WITH_ABBREVIATION = /\b(?:[A-Z]|U\.S|Inc|Corp|Ltd|vs|Mr|Ms|Dr|Jr|Sr|St|e\.g|i\.e|No)[.!?]\z/

  belongs_to :company, optional: true
  has_many :reactions, -> { order(:position, :id) }, class_name: "NewsItem::Reaction", dependent: :delete_all, inverse_of: :news_item

  enum :category, CATEGORIES.index_with(&:itself), validate: true

  normalizes :slug, with: -> { it.strip.downcase }
  normalizes :source, with: -> { it.strip.presence }

  validates :slug, :published_on, :headline, :summary, :url, presence: true
  validates :slug, uniqueness: true

  scope :newest_first, -> { order(published_on: :desc, position: :asc, id: :desc) }
  scope :in_categories, ->(categories) { categories.empty? ? all : where(category: categories) }
  scope :matching, ->(query) {
    next all if query.blank?

    left_joins(:company).where(SEARCHED_COLUMNS.map { "#{it} LIKE :pattern ESCAPE '\\'" }.join(" OR "), pattern: "%#{sanitize_sql_like(query)}%")
  }

  def lead_sentence
    leads = (1..sentences.size).lazy.map { |count| sentences.first(count).join(" ") }
    leads.find { it.sub(LEADING_NON_LETTERS, "").length >= LEAD_MIN_LENGTH } || summary.squish
  end

  private

  def sentences
    summary.squish.split(SENTENCE_BREAK)
      .slice_when { |fragment, _next_fragment| !ENDS_WITH_ABBREVIATION.match?(fragment) }
      .map { |fragments| fragments.join(" ") }
  end
end
