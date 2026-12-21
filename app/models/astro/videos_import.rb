class Astro::VideosImport
  RESET_ATTRIBUTES = {event: nil, position: 0, conference: nil, series: nil, presenter_name: nil, presenter_role: nil, presenter_company: nil,
                      interviewer_name: nil, description: nil, duration_seconds: nil}.freeze

  def initialize(astro: AstroData.new(root: AstroConfig.root_path))
    @astro = astro
  end

  def call
    videos = [*conference_2025_videos, *conference_2026_videos, *interviews]
    Video.where(event: nil).where.not(id: videos).destroy_all
    videos
  end

  private

  attr_reader :astro

  def conference_2025_videos
    conference = Conference.find_by(year: 2025) or return []

    astro.read("src/data/talks.js", export: "talks").values.select { it["youtubeId"].present? }.each_with_index.filter_map do |entry, position|
      talk = Talk.find_by(slug: entry["id"]) or next
      save_video(entry["youtubeId"], talk:, title: entry["title"], recorded_on: conference.starts_on, position:, conference:)
    end
  end

  def conference_2026_videos
    conference = Conference.find_by(year: 2026) or return []
    talk_videos = astro.read("src/data/videos-2026.js", export: "talkVideos2026")
    openings = astro.read("src/data/videos-2026.js", export: "openingVideos2026")
    stage_order = (0..).each

    astro.read("src/data/schedule-2026.js", export: "days").flat_map do |day|
      recorded_on = Date.parse(day["date"])
      opening_videos = openings.select { it["day"] == day["n"] }.map do |opening|
        save_video(opening["youtubeId"], title: opening["title"], recorded_on:, position: stage_order.next, conference:,
          presenter_name: opening["speaker"], presenter_company: company_named(opening["org"]), duration_seconds: opening["seconds"])
      end
      talk_videos_of_day = day["blocks"].flat_map { it["sessions"].to_a }.reject { it["tba"] }.filter_map do |session|
        video = talk_videos[speaker_key(session["speaker"])] or next
        talk = Talk.find_by(slug: "2026-#{session["speaker"].parameterize}") or next
        save_video(video["youtubeId"], talk:, title: talk.display_title, recorded_on:, position: stage_order.next, conference:,
          duration_seconds: video["seconds"])
      end
      opening_videos + talk_videos_of_day
    end
  end

  def interviews
    publish_dates = astro.read("src/content/youtube-dates.json", export: "default")

    astro.read("src/data/em-videos.js", export: "emVideos").values.filter_map do |entry|
      date = publish_dates[entry["youtubeId"]] || entry["date"]
      next if entry["youtubeId"].blank? || date.blank?

      save_video(entry["youtubeId"], title: entry["title"], recorded_on: Date.parse(date), series: entry["series"], presenter_name: entry["guest"],
        presenter_role: entry["guestRole"], presenter_company: company_named(entry["guestCompany"]), interviewer_name: entry["interviewer"],
        description: entry["description"])
    end
  end

  def save_video(youtube_id, talk: nil, **attributes)
    video = Video.find_or_initialize_by(youtube_id:)
    return video if video.meetup_recording?

    video.update!(**RESET_ATTRIBUTES, summary: summaries.video(youtube_id), **attributes)
    Video::Chapter.find_or_initialize_by(talk:).update!(video:, position: 0, start_second: nil, open_mic: false, summary: nil) if talk
    video.chapters.where.not(talk:).delete_all
    video
  end

  def company_named(name) = (Company.identify_or_create!(name) if name.present?)

  def speaker_key(name)
    tokens = I18n.transliterate(name.to_s.gsub(/\([^)]*\)/, " ")).downcase.gsub(/[^a-z\s]/, " ").split
    [tokens.first, tokens.last].compact.uniq.join("-")
  end

  def summaries = @summaries ||= Astro::TalkSummaries.new(astro:)
end
