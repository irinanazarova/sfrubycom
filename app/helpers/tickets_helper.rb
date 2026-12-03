module TicketsHelper
  # The classes that the tagged-events extension of Plausible turns into a "Ticket click" event with the placement
  # as a property (Site settings → Custom properties lists `placement`). No click script is needed
  def ticket_event_class(placement) = "plausible-event-name=Ticket+click plausible-event-placement=#{placement}"
end
