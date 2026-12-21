class Astro::NewsImport
  def initialize(astro: AstroData.new(root: AstroConfig.root_path))
    @astro = astro
  end

  def call
    items = astro.read("src/content/news.json", export: "default").map.with_index { |entry, position| import(entry, position:) }
    NewsItem.where.not(id: items).destroy_all
    items
  end

  private

  attr_reader :astro

  def import(entry, position:)
    item = NewsItem.find_or_initialize_by(slug: entry["id"])
    NewsItem.transaction do
      item.update!(
        published_on: entry["date"],
        headline: entry["headline"],
        summary: entry["summary"],
        url: entry["link"],
        category: entry["category"].downcase,
        source: entry["source"],
        position:,
        company: entry["startupName"].presence&.then { Company.identify(it) }
      )
      item.reactions.delete_all
      entry["reactions"].to_a.each_with_index do |reaction, position|
        item.reactions.create!(title: reaction["title"], author: reaction["author"], url: reaction["link"], position:)
      end
    end
    item
  end
end
