class CheckIn::LumaImport
  def initialize(client: Luma::Client.new(api_key: LumaConfig.api_key, calendar_id: LumaConfig.calendar_id, api_host: LumaConfig.api_host))
    @client = client
  end

  def call(gathering, at: Time.current)
    gathering.update!(check_ins_attempted_at: at)
    gathering.replace_check_ins!(first_check_ins_by_email(gathering.luma_id), at:)
  end

  private

  attr_reader :client

  def first_check_ins_by_email(luma_id)
    client.guests(luma_id).each_with_object({}) do |guest, first_check_ins|
      email = guest["user_email"].presence
      checked_in_at = first_check_in(guest)
      next unless email && checked_in_at

      first_check_ins[email] = [first_check_ins[email], checked_in_at].compact.min
    end
  end

  def first_check_in(guest) = guest["event_tickets"].to_a.filter_map { it["checked_in_at"]&.in_time_zone }.min
end
