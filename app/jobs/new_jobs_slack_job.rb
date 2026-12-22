class NewJobsSlackJob < ApplicationJob
  queue_as :default
  retry_on Slack::Webhook::Error, wait: :polynomially_longer, attempts: 5

  def perform(job_ids)
    NewJobsNotifier.new(Job.listed.includes(:company).where(id: job_ids).order(:id).to_a).deliver
  end
end
