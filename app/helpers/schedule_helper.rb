module ScheduleHelper
  def conference_time(time, conference) = l(time.in_time_zone(conference.time_zone), format: :clock_lowercase)

  def conference_time_range(starts_at, ends_at, conference)
    starts_at, ends_at = [starts_at, ends_at].map { it.in_time_zone(conference.time_zone) }
    same_half_of_day = starts_at.strftime("%P") == ends_at.strftime("%P")
    "#{l(starts_at, format: same_half_of_day ? :clock_without_meridiem : :clock_lowercase)}-#{l(ends_at, format: :clock_lowercase)}"
  end

  def conference_dates(conference)
    from, to = conference.starts_on, conference.ends_on
    (from.month == to.month) ? "#{l(from, format: :month_day)}-#{to.day}, #{to.year}" : "#{l(from, format: :month_day)}-#{l(to, format: :month_day_year)}"
  end

  def day_anchor(day) = "day#{day.number}"

  def talk_sheet_id(talk, sheet_per:) = sheet_by_speaker?(talk, sheet_per) ? "speaker-#{talk.speakers.first.person.slug}" : "talk-#{talk.slug}"

  def talk_sheet_deep_link(talk, sheet_per:) = sheet_by_speaker?(talk, sheet_per) ? "speaker=#{talk.speakers.first.person.slug}" : "##{talk.slug}"

  private

  def sheet_by_speaker?(talk, sheet_per) = sheet_per == :speaker && talk.speakers.first.present?
end
