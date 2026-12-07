module EventsHelper
  def registration_status(event)
    if event.spots_left? then "#{pluralize(event.spots_remaining, "spot")} left"
    elsif event.registration_open? then "Registration open"
    end
  end

  def short_date_range(starts_on, ends_on)
    start = l(starts_on, format: :month_day)
    return start if ends_on == starts_on

    finish = (ends_on.month == starts_on.month) ? ends_on.day : l(ends_on, format: :month_day)
    "#{start}–#{finish}"
  end
end
