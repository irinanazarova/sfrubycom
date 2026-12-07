module VideosHelper
  THUMBNAIL_SIZE = "mqdefault"

  def video_thumbnail_url(video) = "https://img.youtube.com/vi/#{video.youtube_id}/#{THUMBNAIL_SIZE}.jpg"

  def video_timestamp(start_second)
    hours, rest = start_second.divmod(1.hour.to_i)
    minutes, seconds = rest.divmod(1.minute.to_i)
    hours.positive? ? format("%d:%02d:%02d", hours, minutes, seconds) : format("%d:%02d", minutes, seconds)
  end

  def talk_byline(talk)
    names = talk.speakers.map { it.person.name }.join(" & ")
    companies = talk.speakers.filter_map(&:company).map(&:name).uniq
    companies.any? ? "#{names} (#{companies.join(", ")})" : names
  end
end
