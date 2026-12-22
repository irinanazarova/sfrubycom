module EventsHelper
  def registration_status(event)
    if !event.registration_open? then nil
    elsif event.fully_booked? then "Fully booked"
    elsif event.spots_left? then "#{pluralize(event.spots_remaining, "spot")} left"
    else "Registration open"
    end
  end
end
