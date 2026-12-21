class NewJobsNotifier
  include Rails.application.routes.url_helpers

  MAX_LISTED_JOBS = 12
  DETAILS_INDENT = "   "
  DETAILS_SEPARATOR = " · "

  def self.deliver_later(jobs)
    NewJobsSlackJob.perform_later(jobs.map(&:id)) if deliverable?(jobs)
  end

  def self.deliverable?(jobs) = SlackConfig.jobs_configured? && jobs.any?

  def initialize(jobs)
    @jobs = jobs.partition(&:entry_level?).flatten
  end

  def deliver
    Slack::Webhook.new(url: SlackConfig.jobs_webhook_url).post(message) if self.class.deliverable?(jobs)
  end

  def message
    listed = jobs.first(MAX_LISTED_JOBS)
    more_count = jobs.size - listed.size
    [
      jobs.one? ? "New on the #{AppConfig.app_name} jobs board:" : "#{jobs.size} new on the #{AppConfig.app_name} jobs board:",
      *listed.map { line(it) },
      ("…and #{more_count} more at #{Slack::Mrkdwn.link(jobs_url)}" if more_count.positive?),
      ("All entry-level roles: #{Slack::Mrkdwn.link(jobs_url(level: "entry"))}" if jobs.any?(&:entry_level?))
    ].compact.join("\n")
  end

  private

  attr_reader :jobs

  def default_url_options = AppConfig.url_options

  def line(job) = [headline(job), details(job)].compact_blank.join("\n#{DETAILS_INDENT}")

  def headline(job)
    entry_level_tag = " · *Entry level*" if job.entry_level?
    "• *#{Slack::Mrkdwn.escape(job.company.name)}*: #{Slack::Mrkdwn.link(jobs_url(anchor: job.slug), job.title)}#{entry_level_tag}"
  end

  def details(job) = [job.location, (job.salary if job.disclosed_salary?)].compact_blank.map { Slack::Mrkdwn.escape(it) }.join(DETAILS_SEPARATOR)
end
