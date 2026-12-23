module VideosHelper
  def video_row_title(row)
    return t("videos.full_recording") if row.full_recording?

    row.talk&.display_title || row.video.title
  end

  def video_row_byline(row)
    return talk_byline(row.talk) if row.talk
    return t("videos.hosted_by", name: row.video.interviewer_name) if row.video.hosted_only?

    presenter_byline(row.video)
  end

  def video_row_source(row) = row.video.event&.name || row.video.conference&.name || row.video.series || t("videos.evil_martians")

  def video_duration(video) = t("videos.duration", count: video.duration.in_minutes.round)

  def video_row_meta(row) = [video_row_byline(row), video_row_source(row), l(row.video.recorded_on, format: :month_year)].compact_blank.join(" · ")

  def talk_credits(talk)
    companies = talk.speaker_company_names
    talk.speaker_names.join(" & ") + (companies.any? ? " (#{companies.join(", ")})" : "")
  end

  private

  def talk_byline(talk) = names_with_company(talk.speaker_names.join(", "), talk.speakers.first&.company)

  def presenter_byline(video)
    names_with_company([video.presenter_name, video.presenter_role].compact_blank.join(", "), video.presenter_company)
  end

  def names_with_company(names, company)
    return if names.blank?

    company ? "#{names} (#{company.name})" : names
  end
end
