module ScholarshipHelper
  LAST_DAY_TO_APPLY = Date.new(2026, 10, 30)

  def scholarship_deadline = LAST_DAY_TO_APPLY.in_time_zone(AppConfig.time_zone).end_of_day

  def scholarship_closed? = Time.current > scholarship_deadline

  def scholarship_deadline_text = "#{scholarship_deadline.strftime("%B %-d, %-l:%M %P")} Pacific"
end
