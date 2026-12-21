class Astro::TalksImport
  Result = Data.define(:talks, :unmatched_recordings)

  NOT_A_COMPANY = /\A(?:independent|freelance|self-employed|looking for work|retired|stealth|student|none)\z|\.com\z/i
  SPEAKER_SEPARATOR = /\s*(?:&|,|\band\b)\s*/
  MEETUP_MATCH_WINDOW = 31.days
  MIN_CFP_BIO_CHARACTERS = 40

  def initialize(astro: AstroData.new(root: AstroConfig.root_path))
    @astro = astro
  end

  def call
    Astro::CompanyAliases.new.call
    @unmatched_recordings = []
    talks = [*conference_2025_talks, *meetup_talks, *conference_2026_talks]
    Result.new(talks:, unmatched_recordings: @unmatched_recordings)
  end

  private

  attr_reader :astro

  def conference_2025_talks
    conference = Conference.find_by(year: 2025) or return []
    speakers = astro.read("src/data/speakers.js", export: "speakers")

    astro.read("src/data/talks.js", export: "talks").values.filter_map do |entry|
      next unless Talk::KINDS.include?(entry["type"])

      demo_company = Company.find_by(slug: Company.normalize_value_for(:slug, entry["id"].delete_suffix("-demo"))) if entry["type"] == "demo"
      talk = save_talk(entry["id"], title: entry["title"], kind: entry["type"], description: entry["description"], conference:, company: demo_company)
      speaker_ids = Array(entry["speakers"].presence || entry["speakerId"])
      attach_speakers(talk, speaker_ids.filter_map { speakers[it] }) do |speaker|
        {company: demo_company || company_for(speaker["company"]), role: speaker["role"], bio: speaker["bio"]}
      end
      talk
    end
  end

  def meetup_talks
    astro.read("src/data/meetup-recordings.js", export: "getAllMeetupRecordings").flat_map do |recording|
      event = event_for(recording)
      unless event
        @unmatched_recordings << recording["id"]
        next []
      end

      video = save_video(recording, event)
      talks = recording["talks"].each_with_index.map do |entry, position|
        talk = save_talk("#{recording["id"]}-#{entry["title"].parameterize.first(60)}", title: entry["title"], kind: "talk", event:)
        company = company_for(entry["company"])
        names = entry["speaker"].split(SPEAKER_SEPARATOR).map { {"name" => it} }
        attach_speakers(talk, names) { {company:} }
        save_chapter(video, talk, position:, timestamp: entry["timestamp"].to_i, open_mic: entry["openMic"] == true,
          summary: summaries.chapter(recording["id"], position))
        talk
      end
      video.chapters.where.not(talk: talks).delete_all if video
      talks
    end
  end

  def save_video(recording, event)
    return if recording["youtubeId"].blank?

    Video.find_or_initialize_by(youtube_id: recording["youtubeId"]).tap do
      it.update!(title: recording["title"], event:, recorded_on: Date.parse(recording["date"]), summary: summaries.recording(recording["id"]))
    end
  end

  def save_chapter(video, talk, position:, timestamp:, open_mic:, summary:)
    return unless video

    start_second = timestamp if timestamp.positive? || position.zero?
    Video::Chapter.find_or_initialize_by(talk:).update!(video:, position:, start_second:, open_mic:, summary:)
  end

  def summaries = @summaries ||= Astro::TalkSummaries.new(astro:)

  def conference_2026_talks
    conference = Conference.find_by(year: 2026) or return []
    profiles = astro.read("src/data/conference-2026.js", export: "conferenceSpeakers").index_by { it["name"] }

    cfp_entries = astro.read("src/content/cfp-talks.json", export: "default").index_by { Astro::SpeakerKey.for(it.dig("speaker", "name")) }
    speakers_2025 = astro.read("src/data/speakers.js", export: "speakers").values.index_by { Astro::SpeakerKey.for(it["name"]) }

    astro.read("src/data/schedule-2026.js", export: "days").flat_map { it["blocks"] }.select { it["sessions"] }.flat_map do |block|
      block["sessions"].map do |session|
        kind = (block["kind"] == "keynote") ? "keynote" : "talk"
        key = Astro::SpeakerKey.for(session["speaker"])
        cfp = cfp_entries[key] || {}
        profile = profiles.fetch(session["speaker"], {"name" => session["speaker"]})
        talk = save_talk("2026-#{session["speaker"].parameterize}", title: session["title"], kind:, conference:, description: profile["pitch"],
          cfp_id: cfp["id"], cfp_title: cfp["title"]&.squish, cfp_abstract: cfp["abstract"]&.strip.presence)
        cfp_speaker = cfp["speaker"] || {}
        socials = Person::SocialLink.parse([*speakers_2025.dig(key, "socials"), cfp_speaker["socials"]]).map(&:url).presence
        attach_speakers(talk, [profile.merge("socials" => socials)]) do
          {company: company_for(profile.dig("orgs", 0, "name") || session["org"]), role: cfp_speaker["role"].presence,
           bio: substantial_cfp_bio(cfp_speaker["bio"]) || profile["bio"], sprite: profile["pixel"], share_card: "/speaker-card/#{key}.gif"}
        end
        talk
      end
    end
  end

  def substantial_cfp_bio(bio) = bio.to_s.strip.then { it if it.length >= MIN_CFP_BIO_CHARACTERS }

  def save_talk(slug, **attributes)
    Talk.find_or_initialize_by(slug:).tap { it.update!(attributes) }
  end

  def attach_speakers(talk, speakers)
    kept = speakers.each_with_index.map do |speaker, position|
      person = person_for(speaker)
      details = yield(speaker)
      sprite = details.delete(:sprite)
      share_card = details.delete(:share_card)
      talk_speaker = talk.speakers.find_or_initialize_by(person:)
      talk_speaker.update!(**details, position:)
      attach_file(talk_speaker.sprite, sprite)
      attach_file(talk_speaker.share_card, share_card)
      person
    end
    talk.speakers.where.not(person: kept).delete_all
  end

  def person_for(speaker)
    person = Person.find_or_initialize_by(slug: speaker["id"].presence || speaker["name"].parameterize)
    person.update!(name: speaker["name"], socials: speaker["socials"] || person.socials)
    attach_file(person.photo, speaker["image"])
    person
  end

  def company_for(raw)
    name = raw.to_s.sub(Company::Alias::LEGAL_SUFFIX, "").split(/,\s*/).first.to_s.squish
    return if name.blank? || NOT_A_COMPANY.match?(name)

    Company.identify_or_create!(name)
  end

  def event_for(recording)
    date = Date.parse(recording["date"])
    meetups = Event.where(starts_at: (date - MEETUP_MATCH_WINDOW).beginning_of_day..(date + MEETUP_MATCH_WINDOW).end_of_day)
    meetups.find { it.local_date == date } || nearest_hosted_by(meetups, recording["venue"], date)
  end

  def nearest_hosted_by(meetups, venue, date)
    host = Company.identify(venue.to_s.sub(Event::LumaSync::HOST_SUFFIX, ""))
    meetups.select { host && it.host_company_id == host.id }.min_by { (it.local_date - date).abs }
  end

  def attach_file(attachment, path)
    return if attachment.attached? || path.blank?

    image = astro.public_image(path) or return
    attachment.attach(io: image.io, filename: image.filename)
  end
end
