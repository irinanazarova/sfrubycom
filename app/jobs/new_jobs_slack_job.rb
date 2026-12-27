class NewJobsSlackJob < ApplicationJob
  include RunLogged

  queue_as :default
  retry_on Slack::Webhook::Error, wait: :polynomially_longer, attempts: 5

  def perform(job_ids)
    jobs = Job.listed.includes(:company).where(id: job_ids).order(:id).to_a
    return self.run_comment = "Nothing posted: none of the approved jobs is on the board anymore" if jobs.empty?
    return self.run_comment = "Nothing posted: the Slack webhook is not set" unless NewJobsNotifier.deliverable?(jobs)

    roles = jobs.map { "#{it.company.name}: #{it.title}" }.join("; ")
    self.run_comment = "To announce: #{roles}"
    NewJobsNotifier.new(jobs).deliver
    self.run_comment = "Announced: #{roles}"
  end
end
