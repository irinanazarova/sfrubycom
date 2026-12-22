module Video::Timestamp
  FORMAT = /\A(?:(?<hours>\d{1,2}):(?=\d{1,2}:))?(?<minutes>\d{1,3}):(?<seconds>[0-5]\d)\z/

  def self.parse(text)
    parts = text.to_s.strip.match(FORMAT) or return
    parts[:hours].to_i.hours.to_i + parts[:minutes].to_i.minutes.to_i + parts[:seconds].to_i
  end

  def self.format(second)
    return if second.nil?

    minutes, seconds = second.divmod(1.minute.to_i)
    hours, minutes = minutes.divmod(1.hour.in_minutes.to_i)
    hours.positive? ? Kernel.format("%d:%02d:%02d", hours, minutes, seconds) : Kernel.format("%d:%02d", minutes, seconds)
  end
end
