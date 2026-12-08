class NewsItem::Feed
  CATEGORY_PARAM = "category"
  SEARCH_PARAM = "q"
  PARAMS = [CATEGORY_PARAM, SEARCH_PARAM].freeze
  VALUE_SEPARATOR = ","

  Category = Data.define(:key, :selected)

  attr_reader :query

  def initialize(items, filters: {})
    @items = items
    @selected = filters[CATEGORY_PARAM].to_s.split(VALUE_SEPARATOR) & NewsItem::CATEGORIES
    @query = filters[SEARCH_PARAM].to_s.strip
  end

  def results = @results ||= @items.in_categories(@selected).matching(query).newest_first.to_a

  def categories
    present = @items.distinct.pluck(:category)
    NewsItem::CATEGORIES.intersection(present).map { Category.new(key: it, selected: @selected.include?(it)) }
  end

  def any_category? = @selected.empty?

  def params = {CATEGORY_PARAM => @selected.join(VALUE_SEPARATOR), SEARCH_PARAM => query}.compact_blank

  def params_toggling(category_key)
    toggled = @selected.include?(category_key) ? @selected - [category_key] : @selected + [category_key]
    params.merge(CATEGORY_PARAM => (NewsItem::CATEGORIES & toggled).join(VALUE_SEPARATOR)).compact_blank
  end

  def params_for_any_category = params.except(CATEGORY_PARAM)
end
