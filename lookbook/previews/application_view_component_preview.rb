# @hidden
class ApplicationViewComponentPreview < ViewComponentContrib::Preview::Base
  self.abstract_class = true

  layout "lookbook/preview_layout"

  private

  def build_user(name: "Alice", email: "alice@example.com", id: nil)
    User.new(name:, email:).tap { it.id = id }
  end

  def build_event(name: "SF Ruby Meetup, December @ Sentry", starts_at: Time.zone.parse("2026-12-16 01:00 UTC"), **attributes)
    Event.new(name:, starts_at:, ends_at: starts_at + 3.hours, time_zone: "America/Los_Angeles", kind: "meetup",
      luma_url: "https://luma.com/sfruby-december", venue: "Sentry HQ", **attributes)
  end

  def build_recording(title: "SF Bay Area Ruby Meetup - August 2026", host: "Gusto", talks: [])
    chapters = talks.map do |talk_title, speaker_names, company_name, start_second|
      speakers = speaker_names.map { Talk::Speaker.new(person: Person.new(name: it), company: company_name && Company.new(name: company_name)) }
      Video::Chapter.new(talk: Talk.new(title: talk_title, speakers:), start_second:)
    end
    Video.new(youtube_id: "9-PWz9nbrT8", title:, event: build_event(host_company: Company.new(name: host)), chapters:)
  end

  def build_job(title: "Staff Software Engineer, Payroll Platform", company: Company.new(name: "Gusto", industry: "HR / Payroll", growth_stage: "large"), **attributes)
    Job.new(slug: title.parameterize, title:, company:, location: "San Francisco, CA (Hybrid)", employment_type: "Full-time", salary: "$212K - $269K",
      description: "Gusto runs payroll for 400,000 small businesses on one of the largest Rails monoliths. This engineer owns the payroll platform.",
      chips: ["Backend", "Payments", "Sidekiq", "Mentorship"], url: "https://jobs.example.com/gusto", posted_on: Date.new(2026, 11, 1), **attributes)
  end

  def build_host(name: "Sentry", profile: {}, open_source: [])
    Company.new(slug: name.parameterize, name:, url: "https://#{name.parameterize}.example.com", founded_year: 2008,
      host_profile: HostProfile.new(summary: "Application monitoring that helps developers see what actually matters.",
        ruby_connection: "Maintains sentry-ruby, the error tracking SDK most Rails apps ship with.", tag: "Ruby SDK", **profile),
      open_source_projects: open_source.map { |project_name, description| OpenSourceProject.new(name: project_name, description:, url: "https://github.com/getsentry/#{project_name}") })
  end

  def build_startup(name: "Bolt.new", **attributes)
    Company.new(slug: name.parameterize, name:, url: "https://#{name.parameterize}.example.com", ruby_product: true,
      description: "AI-native browser tool for building and deploying full-stack web apps with zero code.", **attributes)
  end
end
