module ScheduleHelper
  def schedule_event_link_label(block)
    return "Details" unless block.luma_url?

    block.ends_at.past? ? "See on Luma" : "RSVP on Luma"
  end

  def conference_time(time, conference) = l(time.in_time_zone(conference.time_zone), format: :clock_lowercase)

  def conference_time_range(starts_at, ends_at, conference)
    starts_at, ends_at = [starts_at, ends_at].map { it.in_time_zone(conference.time_zone) }
    same_half_of_day = starts_at.strftime("%P") == ends_at.strftime("%P")
    "#{l(starts_at, format: same_half_of_day ? :clock_without_meridiem : :clock_lowercase)}-#{l(ends_at, format: :clock_lowercase)}"
  end

  def conference_dates(conference) = "#{conference_dates_without_year(conference)}, #{conference.ends_on.year}"

  def conference_dates_without_year(conference)
    first_day, last_day = conference.starts_on, conference.ends_on
    first_text = l(first_day, format: :month_day)
    return first_text if first_day == last_day

    same_month = first_day.month == last_day.month
    "#{first_text}-#{same_month ? last_day.day : l(last_day, format: :month_day)}"
  end

  def day_anchor(day) = "day#{day.number}"

  def talk_sheet_id(talk, sheet_per:) = sheet_by_speaker?(talk, sheet_per) ? "speaker-#{talk.speakers.first.person.slug}" : "talk-#{talk.slug}"

  def talk_sheet_deep_link(talk, sheet_per:) = sheet_by_speaker?(talk, sheet_per) ? "speaker=#{talk.speakers.first.person.slug}" : "##{talk.slug}"

  def archived_talk_path(talk)
    if talk.conference.year == 2025
      schedule_2025_path(anchor: talk.slug)
    else
      conference_2026_path(speaker: talk.speakers.first.person.slug)
    end
  end

  private

  def sheet_by_speaker?(talk, sheet_per) = sheet_per == :speaker && talk.speakers.first.present?
end
