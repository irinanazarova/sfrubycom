module VideosHelper
  def video_row_title(row)
    return t("videos.full_recording") if row.full_recording?

    row.talk&.display_title || row.video.title
  end

  def video_row_byline(row)
    video = row.video
    return t("videos.hosted_by", name: video.interviewer_name) if !row.talk && video.hosted_only?

    names, company = if row.talk
      [row.talk.speakers.map { it.person.name }.join(", "), row.talk.speakers.first&.company&.name]
    else
      [[video.presenter_name, video.presenter_role].compact_blank.join(", "), video.presenter_company&.name]
    end
    return if names.blank?

    company ? "#{names} (#{company})" : names
  end

  def video_row_source(row) = row.video.event&.name || row.video.conference&.name || row.video.series || t("videos.evil_martians")

  def video_duration(video) = t("videos.duration", count: video.duration_seconds.seconds.in_minutes.round)

  def video_row_meta(row) = [video_row_byline(row), video_row_source(row), l(row.video.recorded_on, format: :month_year)].compact_blank.join(" · ")
end
