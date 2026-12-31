# @hidden
class ApplicationViewComponentPreview < ViewComponentContrib::Preview::Base
  self.abstract_class = true

  layout "lookbook/preview_layout"

  private

  def build_user(name: "Alice", email: "alice@example.com", id: nil)
    User.new(name:, email:).tap { it.id = id }
  end

  def build_profile(name: "Ada Lovelace", handle: "ada", **attributes)
    user = build_user(name:, email: "ada@example.com")
    user.build_profile(handle:, headline: "Senior Rails engineer, into Hotwire and Postgres", location: "Oakland, CA", **attributes)
  end

  def build_event(name: "SF Ruby Meetup, December @ Sentry", starts_at: Time.zone.parse("2026-12-16 01:00 UTC"), **attributes)
    Event.new(name:, starts_at:, ends_at: starts_at + 3.hours, time_zone: "America/Los_Angeles", kind: "meetup",
      luma_url: "https://luma.com/sfruby-december", venue: "Sentry HQ", **attributes)
  end

  def build_conference(year: 2027, starts_on: Date.new(year, 9, 9), ends_on: starts_on, **attributes)
    Conference.new(year:, name: "San Francisco Ruby Conference #{year}", starts_on:, ends_on:, venue: "SFJAZZ", luma_url: "https://luma.com/sfrubyconf#{year}", **attributes)
  end

  def build_talk_video(title, speaker:, company:, kind: "talk", youtube_id: "lsYyTPKoHEM", recorded_on: Date.new(2026, 11, 10), duration_seconds: 2231)
    talk = Talk.new(title:, kind:, speakers: [Talk::Speaker.new(person: Person.new(name: speaker), company: company && Company.new(name: company))])
    Video.new(youtube_id:, title:, recorded_on:, duration_seconds:).tap { it.chapters.build(talk:) }
  end

  def build_recording(title: "SF Bay Area Ruby Meetup - August 2026", host: "Gusto", talks: [])
    chapters = talks.map do |talk_title, speaker_names, company_name, start_second|
      speakers = speaker_names.map { Talk::Speaker.new(person: Person.new(name: it), company: company_name && Company.new(name: company_name)) }
      Video::Chapter.new(talk: Talk.new(title: talk_title, speakers:), start_second:)
    end
    Video.new(youtube_id: "9-PWz9nbrT8", title:, recorded_on: Date.new(2026, 8, 25), event: build_event(host_company: Company.new(name: host)), chapters:)
  end

  def build_interview(**attributes)
    Video.new(youtube_id: "E-NJ-NhY5dk", title: "Edward Kim (Gusto) - Startups on Rails", recorded_on: Date.new(2025, 7, 16), series: "Startups on Rails",
      presenter_name: "Edward Kim", presenter_role: "Co-Founder & CTO", presenter_company: Company.new(name: "Gusto"), interviewer_name: "Irina Nazarova",
      description: "Edward Kim, co-founder and CTO of Gusto, talks with Irina Nazarova about scaling a Rails-built unicorn.", **attributes)
  end

  def build_job(title: "Staff Software Engineer, Payroll Platform", company: Company.new(name: "Gusto", industry: "HR / Payroll", growth_stage: "large"), **attributes)
    Job.new(slug: title.parameterize, title:, company:, location: "San Francisco, CA (Hybrid)", employment_type: "Full-time", salary: "$212K - $269K",
      description: "Gusto runs payroll for 400,000 small businesses on one of the largest Rails monoliths. This engineer owns the payroll platform.",
      chips: ["Backend", "Payments", "Sidekiq", "Mentorship"], url: "https://jobs.example.com/gusto", posted_on: Date.new(2026, 11, 1), **attributes)
  end

  def build_skyline(roles_by_company: {"Chime" => 11, "Gusto" => 7, "Fleetio" => 6, "Binti" => 5, "AppFolio" => 4, "Persona" => 2, "Buildkite" => 2, "TRMNL" => 1, "Tern" => 1})
    Job::Skyline.new(roles_by_company.flat_map { |name, roles_count|
      company = Company.new(name:)
      Array.new(roles_count) { |index| build_job(title: index.zero? ? "New Grad Engineer" : "Software Engineer", company:) }
    })
  end

  def build_shortlist
    Job::Shortlist.new([build_job, build_job(title: "New Grad Engineer")])
  end

  def build_proposal(title: "Three minutes of CI", **attributes)
    Proposal.new(id: 1, title:, speaker_name: "Ada Lovelace", company_name: "Engines", duration_minutes: 20, open_to_later_dates: true,
      description: "Our test suite took 22 minutes. Now it takes 3, on one machine.", links: ["https://github.com/ada/engine"], **attributes)
  end

  def build_news_item(headline: "Gusto raises $200M Series F at a $10B valuation", **attributes)
    NewsItem.new(slug: headline.parameterize, headline:, published_on: Date.new(2026, 11, 3), category: "funding", source: "TechCrunch",
      summary: "Gusto raised $200M led by Fidelity, at a $10B valuation. The round funds its payroll platform and 300 hires.",
      url: "https://news.example.com/gusto", **attributes)
  end

  def build_post(title: "December at Sentry: cheap Ruby, a sunken ship and Poetry", body: "Thank you for coming!", published_at: Time.zone.local(2026, 12, 22), **attributes)
    Post.new(slug: title.parameterize, title:, body:, published_at:, summary: "What we learned at the last SF Ruby meetup of 2026, with the talks to watch and the projects to star.",
      author: Person.new(name: "Irina Nazarova"), **attributes)
  end

  def build_repository(full_name: "crmne/ruby_llm", **attributes)
    Repository.new(full_name:, description: "The Ruby AI framework.", language: "Ruby", stars_count: 4549, **attributes)
  end

  def build_photo_album(title: "Conference Film Roll 1", photos_count: 8, **attributes)
    photo_urls = (1..photos_count).map { "https://storage.googleapis.com/sfruby-photo-gallery/conf2025-film1/film1_#{it.to_s.rjust(2, "0")}.jpg" }
    PhotoAlbum.new(id: 1, slug: title.parameterize, title:, description: "Film photography from SF Ruby Conference 2025", photo_urls:, **attributes)
  end

  def build_sponsor_package(name: "Ruby tier", **attributes)
    SponsorPackage.new(conference: build_conference, name:, price_usd: 10_000, summary: "High visibility",
      benefits: ["Dedicated exhibition space", "Up to 5 conference tickets", "3 featured jobs on the SF Ruby job board"], **attributes)
  end

  def build_sponsor_tier(name, sponsors:, **attributes)
    SponsorTier.new(name:, **attributes).tap do |tier|
      sponsors.each { |sponsor_name, logo_shape| tier.sponsorships.build(company: Company.new(name: sponsor_name, url: "https://#{sponsor_name.parameterize}.example.com", logo_shape:)) }
    end
  end

  def build_host(name: "Sentry", profile: {}, open_source: [], open_roles: [])
    host = Company.new(slug: name.parameterize, name:, url: "https://#{name.parameterize}.example.com", founded_year: 2008,
      host_profile: HostProfile.new(summary: "Application monitoring that helps developers see what actually matters.",
        ruby_connection: "Maintains sentry-ruby, the error tracking SDK most Rails apps ship with.", tag: "Ruby SDK", **profile),
      open_source_projects: open_source.map { |project_name, description| OpenSourceProject.new(name: project_name, description:, url: "https://github.com/getsentry/#{project_name}") })
    build_open_roles(host, open_roles)
  end

  def build_startup(name: "Bolt.new", demo_youtube_id: nil, open_roles: [], **attributes)
    company = Company.new(slug: name.parameterize, name:, url: "https://#{name.parameterize}.example.com", ruby_product: true,
      description: "AI-native browser tool for building and deploying full-stack web apps with zero code.", **attributes)
    if demo_youtube_id
      video = Video.new(youtube_id: demo_youtube_id, title: "#{name} demo", recorded_on: Date.new(2025, 11, 19))
      company.demo_talks.build(kind: "demo", title: "#{name} demo").build_video_chapter(video:)
    end
    build_open_roles(company, open_roles)
  end

  def build_open_roles(company, titles)
    titles.each { |title| company.listed_jobs.build(slug: title.parameterize, title:, location: "Remote (US)") }
    company
  end

  def build_conference_2026
    Conference.new(year: 2026, name: "San Francisco Ruby Conference 2026", starts_on: Date.new(2026, 11, 10), ends_on: Date.new(2026, 11, 12),
      venue: "SFJAZZ", time_zone: "America/Los_Angeles")
  end

  def build_conference_talk(speaker:, title:, company: nil, kind: "talk", **speaker_attributes)
    person = Person.new(name: speaker, slug: speaker.parameterize, socials: speaker_attributes.delete(:socials).to_a, photo: speaker_attributes.delete(:photo))
    Talk.new(slug: "2026-#{person.slug}", title:, kind:, cfp_abstract: speaker_attributes.delete(:abstract),
      speakers: [Talk::Speaker.new(person:, company: company && Company.new(name: company, url: "https://#{company.parameterize}.example.com"), **speaker_attributes)])
  end

  def sample_sprite
    ActiveStorage::Blob.find_by(filename: "sample-sprite.png") ||
      ActiveStorage::Blob.create_and_upload!(io: Rails.public_path.join("logo8bit-mascot.png").open, filename: "sample-sprite.png")
  end

  def build_schedule_block(kind:, starts: "10:05", ends: "11:55", talks: [], group: nil, conference: build_conference_2026, **attributes)
    day = ActiveSupport::TimeZone[conference.time_zone].parse("2026-11-10")
    starts_at, ends_at = [starts, ends].map { day.change(hour: it.split(":").first.to_i, min: it.split(":").last.to_i) }
    ScheduleBlock.new(conference:, kind:, starts_at:, ends_at:, **attributes).tap do |block|
      talks.each_with_index { |talk, position| block.slots.build(talk:, starts_at: starts_at + (position * 40).minutes, position:) }
      block.build_conversation_group(**group) if group
    end
  end
end
