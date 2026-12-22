class Astro::ScheduleImport
  DEFAULT_TITLES_2026 = {"doors" => "Doors open", "welcome" => "Welcome words", "break" => "Break", "lunch" => "Lunch"}.freeze
  AUDIENCES_2026 = {"all" => "everyone", "startups" => "small_teams", "household" => "big_teams"}.freeze
  SESSION_SLOT_TYPES_2025 = %w[keynote talk workshop demo logistics].freeze
  PAUSE_KINDS_2025 = {"break" => "lunch"}.freeze

  def initialize(astro: AstroData.new(root: AstroConfig.root_path))
    @astro = astro
  end

  def call = [*schedule_2025, *schedule_2026]

  private

  attr_reader :astro

  def schedule_2026
    conference = Conference.find_by(year: 2026) or return []

    blocks = astro.read("src/data/schedule-2026.js", export: "days").flat_map do |day|
      save_day(conference, day["date"], theme: day["theme"], tagline: day["tagline"],
        links: day["links"].to_a.map { {"label" => it["label"], "url" => it["href"]} })
      day["blocks"].map { save_block_2026(conference, day["date"], it) }
    end
    keep_only(conference, blocks)
  end

  def save_block_2026(conference, date, entry)
    starts_at = local_time(conference, date, entry["start"])
    block = save_block(conference, starts_at:, track: nil,
      kind: entry["kind"], ends_at: local_time(conference, date, entry["end"]), audience: AUDIENCES_2026[entry["audience"]],
      title: entry["title"] || DEFAULT_TITLES_2026[entry["kind"]], host_name: entry["host"], location: entry["where"], url: entry["href"],
      description: entry["note"] || side_event_description(entry["extra"]))

    sessions = entry["sessions"].to_a
    save_slots(block, sessions.map do |session|
      [Talk.find_by!(slug: "2026-#{session["speaker"].parameterize}"), session["start"] ? local_time(conference, date, session["start"]) : starts_at]
    end)
    save_group(block, entry["group"])
    block
  end

  def side_event_description(extra) = extra && "#{extra["title"]}, #{extra["where"]}. #{extra["note"]}"

  def save_group(block, group)
    return block.conversation_group&.destroy! unless group

    (block.conversation_group || block.build_conversation_group)
      .update!(audience: AUDIENCES_2026.fetch(group["audience"]), title: group["title"], host_names: group["hosts"].to_a)
  end

  def schedule_2025
    conference = Conference.find_by(year: 2025) or return []
    slots = astro.read("src/data/schedule.js", export: "scheduleSlots")
    entries = astro.read("src/data/talks.js", export: "talks")

    (conference.starts_on..conference.ends_on).each { save_day(conference, it.iso8601) }
    assigned = astro.read("src/data/schedule.js", export: "slotAssignments").map { |slot_id, talk_id| [slots.fetch(slot_id), entries.fetch(talk_id), talk_id] }
    blocks = assigned.group_by { |slot, _| slot.values_at("day", "startTime", "track") }.map do |_, group|
      save_block_2025(conference, group)
    end
    keep_only(conference, blocks)
  end

  def save_block_2025(conference, group)
    slot, entry = group.first
    date = (conference.starts_on + slot["day"] - 1).iso8601
    talks = group.filter_map { |_, _, id| Talk.find_by(slug: id, conference:) }
    kind = kind_2025(slot["type"], talks)
    starts_at = local_time(conference, date, slot["startTime"])
    block = save_block(conference, starts_at:, track: slot["track"],
      kind:, ends_at: local_time(conference, date, slot["endTime"]), audience: nil, host_name: nil,
      title: (entry["title"] unless ScheduleBlock.new(kind:).sessions?), location: entry.values_at("venue", "address").compact_blank.join(", ").presence,
      description: (entry["description"] if kind == "event"), url: (entry["link"] if kind == "event"))
    save_slots(block, block.sessions? ? talks.map { [it, starts_at] } : [])
    save_group(block, nil)
    block
  end

  def kind_2025(slot_type, talks)
    return "event" if slot_type == "social"
    return "keynote" if slot_type == "keynote"
    return "talks" if talks.any? && SESSION_SLOT_TYPES_2025.include?(slot_type)

    PAUSE_KINDS_2025.fetch(slot_type, "doors")
  end

  def save_day(conference, date, **attributes)
    conference.days.find_or_initialize_by(date: Date.parse(date)).tap { it.update!(theme: nil, tagline: nil, links: [], **attributes) }
  end

  def save_block(conference, starts_at:, track:, **attributes)
    conference.schedule_blocks.find_or_initialize_by(starts_at:, track:).tap { it.update!(attributes) }
  end

  def save_slots(block, talks_with_starts)
    kept = talks_with_starts.each_with_index.map do |(talk, starts_at), position|
      ScheduleBlock::Slot.find_or_initialize_by(talk:).tap { it.update!(schedule_block: block, starts_at:, position:) }
    end
    block.slots.where.not(id: kept).delete_all
  end

  def keep_only(conference, blocks)
    conference.schedule_blocks.where.not(id: blocks).destroy_all
    blocks
  end

  def local_time(conference, date, hour_minute) = ActiveSupport::TimeZone[conference.time_zone].parse("#{date} #{hour_minute}")
end
