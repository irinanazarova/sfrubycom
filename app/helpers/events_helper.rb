module EventsHelper
  def registration_status(event)
    return unless event.registration_open?
    return "Fully booked" if event.fully_booked?

    event.spots_left? ? "#{pluralize(event.spots_remaining, "spot")} left" : "Registration open"
  end
end
