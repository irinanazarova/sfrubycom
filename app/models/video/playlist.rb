class Video::Playlist
  INTERVIEWS = "studio"
  MEETUPS = "meetups"
  OPEN_MIC = "openmic"
  TALKS = "talks"
  CATEGORIES = [INTERVIEWS, MEETUPS, OPEN_MIC, "keynotes", TALKS, "workshops", "demos"].freeze
  CATEGORY_BY_TALK_KIND = {"keynote" => "keynotes", "talk" => TALKS, "panel" => TALKS, "lightning" => TALKS, "workshop" => "workshops", "demo" => "demos"}.freeze
  CATEGORY_PARAM = "category"
  VIDEO_PARAM = "v"
  START_PARAM = "t"
  PART_PARAM = "part"
  PARAMS = [CATEGORY_PARAM, VIDEO_PARAM, START_PARAM, PART_PARAM].freeze

  Row = Data.define(:video, :chapter, :category) do
    def talk = chapter&.talk

    def start_second = chapter&.start_second.to_i

    def full_recording? = chapter.nil? && video.meetup_recording?

    def key = [video.youtube_id, start_second]

    def summary
      return if category == OPEN_MIC
      return chapter.summary || talk.description if chapter

      video.summary || video.description
    end
  end

  Category = Data.define(:key, :count, :selected)

  def initialize(videos, filters: {})
    @videos = videos.newest_first.to_a
    @category = filters[CATEGORY_PARAM].presence_in(CATEGORIES)
    @youtube_id = filters[VIDEO_PARAM].presence
    @start_second = filters[START_PARAM].to_i
    @part = filters[PART_PARAM].to_i
  end

  attr_reader :category

  def rows = @rows ||= @videos.flat_map { rows_of(it) }

  def results = @results ||= category ? rows.select { it.category == category } : rows

  def chosen? = @youtube_id.present?

  def playing
    @playing ||= linked_row || rows.find { it.video.youtube_id == @youtube_id } || results.first || rows.first
  end

  def playing?(row) = row == playing

  def categories
    counts = rows.map(&:category).tally
    CATEGORIES.filter_map { Category.new(key: it, count: counts[it], selected: it == category) if counts[it] }
  end

  def params_to_play(row) = {CATEGORY_PARAM => category, VIDEO_PARAM => row.video.youtube_id, START_PARAM => row.start_second.nonzero?, PART_PARAM => rows_by_key[row.key].index(row).nonzero?}.compact

  def params_to_filter(category_key) = {CATEGORY_PARAM => category_key, VIDEO_PARAM => @youtube_id, START_PARAM => @start_second.nonzero?, PART_PARAM => @part.nonzero?}.compact

  private

  def linked_row
    rows_at_start = rows_by_key.fetch([@youtube_id, @start_second], [])
    rows_at_start.find.with_index { |_row, index| index == @part } || rows_at_start.first
  end

  def rows_by_key = @rows_by_key ||= rows.group_by(&:key)

  def rows_of(video)
    return meetup_rows(video) if video.meetup_recording?
    return [Row.new(video:, chapter: nil, category: video.conference_id ? TALKS : INTERVIEWS)] if video.chapters.empty?

    video.chapters.map { Row.new(video:, chapter: it, category: CATEGORY_BY_TALK_KIND.fetch(it.talk.kind)) }
  end

  def meetup_rows(video)
    talk_rows = [*video.chapters, nil].each_cons(2).map do |chapter, next_chapter|
      Row.new(video:, chapter:, category: chapter.open_mic_slot?(next_chapter) ? OPEN_MIC : MEETUPS)
    end
    [*talk_rows, Row.new(video:, chapter: nil, category: MEETUPS)]
  end
end
