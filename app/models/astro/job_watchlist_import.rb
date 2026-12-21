class Astro::JobWatchlistImport
  WATCHLIST_FILE = "src/data/job-watchlist.js"

  def initialize(astro: AstroData.new(root: AstroConfig.root_path))
    @astro = astro
  end

  def call
    astro.read(WATCHLIST_FILE, export: "jobWatchlist").filter_map { import(it) }
  end

  private

  attr_reader :astro

  def import(entry)
    location = JobBoard.locate(entry.fetch("board")) or return
    board = JobBoard.find_or_initialize_by(kind: location.kind, org: location.org)
    board.company ||= Company.identify_or_create!(entry.fetch("company"))
    board.evidence = [entry["evidence"], ("HQ: #{entry["hq"]}" if entry["hq"])].compact.join(". ")
    board.save!
    board
  end
end
