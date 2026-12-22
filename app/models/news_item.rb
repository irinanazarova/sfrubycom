class NewsItem < ApplicationRecord
  include Revisable

  CATEGORIES = %w[funding acquisition product traction community].freeze
  LEAD_MIN_LENGTH = 40
  LEADING_NON_LETTERS = /\A[^A-Za-z]*/
  SEARCHED_COLUMNS = %w[news_items.headline news_items.summary news_items.source companies.name].freeze
  SENTENCE_ENDINGS = ".!?"
  SENTENCE_START = /[A-Z0-9"“(]/
  ABBREVIATION = /\b(?:[A-Z]|U\.S|Inc|Corp|Ltd|vs|Mr|Ms|Dr|Jr|Sr|St|e\.g|i\.e|No)\z/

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
    text = summary.squish
    sentences = []
    start = 0
    text.each_char.with_index do |char, index|
      next unless SENTENCE_ENDINGS.include?(char) && sentence_ends_at?(text, index)
      next if ABBREVIATION.match?(text[start...index])

      sentences << text[start..index].strip
      start = index + 1
      lead = sentences.join(" ")
      return lead if lead.sub(LEADING_NON_LETTERS, "").length >= LEAD_MIN_LENGTH
    end
    sentences.join(" ").presence || text
  end

  private

  def sentence_ends_at?(text, index)
    index == text.length - 1 || (text[index + 1] == " " && SENTENCE_START.match?(text[index + 2].to_s))
  end
end
