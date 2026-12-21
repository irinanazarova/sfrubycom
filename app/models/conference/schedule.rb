class Conference::Schedule
  ScheduledDay = Data.define(:day, :rows) do
    delegate :number, :date, :theme, :tagline, :links, to: :day
  end

  attr_reader :conference

  def initialize(conference)
    @conference = conference
  end

  def days
    @days ||= conference.days.map do |day|
      ScheduledDay.new(day:, rows: blocks_by_date.fetch(day.date, []).chunk_while { |earlier, later| earlier.starts_at == later.starts_at }.to_a)
    end
  end

  def next_day(day) = days[days.index(day) + 1]

  def talks = blocks.flat_map(&:slots).map(&:talk)

  def selected_day(speaker_slug = nil) = day_of_speaker(speaker_slug) || days.first

  def day_of_speaker(person_slug)
    block = blocks.find { |candidate| candidate.slots.any? { |slot| slot.talk.speakers.any? { it.person.slug == person_slug } } } or return
    days.find { it.date == block.local_date }
  end

  private

  def blocks
    @blocks ||= conference.schedule_blocks.in_stage_order.includes(:conversation_group,
      slots: {talk: [:video, {speakers: [:company, {person: {photo_attachment: :blob}, sprite_attachment: :blob, share_card_attachment: :blob}]}]}).to_a
  end

  def blocks_by_date = @blocks_by_date ||= blocks.group_by(&:local_date)
end
