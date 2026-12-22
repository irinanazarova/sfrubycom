module ScheduleHelper
  def conference_time(time, conference) = l(time.in_time_zone(conference.time_zone), format: :clock_lowercase)

  def conference_time_range(starts_at, ends_at, conference)
    starts_at, ends_at = [starts_at, ends_at].map { it.in_time_zone(conference.time_zone) }
    same_half_of_day = starts_at.strftime("%P") == ends_at.strftime("%P")
    "#{l(starts_at, format: same_half_of_day ? :clock_without_meridiem : :clock_lowercase)}-#{l(ends_at, format: :clock_lowercase)}"
  end

  def conference_dates(conference) = "#{conference_days(conference)}, #{conference.ends_on.year}"

  def conference_days(conference)
    first_day, last_day = conference.starts_on, conference.ends_on
    return l(first_day, format: :month_day) if first_day == last_day

    "#{l(first_day, format: :month_day)}-#{(first_day.month == last_day.month) ? last_day.day : l(last_day, format: :month_day)}"
  end

  def day_anchor(day) = "day#{day.number}"

  def talk_sheet_id(talk, sheet_per:) = sheet_by_speaker?(talk, sheet_per) ? "speaker-#{talk.speakers.first.person.slug}" : "talk-#{talk.slug}"

  def talk_sheet_deep_link(talk, sheet_per:) = sheet_by_speaker?(talk, sheet_per) ? "speaker=#{talk.speakers.first.person.slug}" : "##{talk.slug}"

  private

  def sheet_by_speaker?(talk, sheet_per) = sheet_per == :speaker && talk.speakers.first.present?
end
