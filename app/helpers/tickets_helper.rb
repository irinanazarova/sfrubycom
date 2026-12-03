module TicketsHelper
  def ticket_event_class(placement) = "plausible-event-name=Ticket+click plausible-event-placement=#{placement}"
end
