class CheckIn::LumaImport
  def initialize(client: Luma::Client.new(api_key: LumaConfig.api_key, calendar_id: LumaConfig.calendar_id, api_host: LumaConfig.api_host))
    @client = client
  end

  def call(gathering, at: Time.current)
    gathering.replace_attendance!(
      checked_in_at_by_digest: first_check_ins_by_digest(gathering.luma_id),
      host_digests: host_digests(gathering.luma_id),
      at:
    )
  end

  private

  attr_reader :client

  def first_check_ins_by_digest(luma_id)
    client.guests(luma_id).each_with_object({}) do |guest, first_check_ins|
      email = guest["user_email"].presence
      checked_in_at = first_check_in(guest)
      next unless email && checked_in_at

      email_digest = EmailMatchable.digest(email)
      first_check_ins[email_digest] = [first_check_ins[email_digest], checked_in_at].compact.min
    end
  end

  def host_digests(luma_id) = client.hosts(luma_id).filter_map { it["email"].presence }.map { EmailMatchable.digest(it) }.uniq

  def first_check_in(guest) = guest["event_tickets"].to_a.filter_map { it["checked_in_at"]&.in_time_zone }.min
end
