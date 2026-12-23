module Mailers
  class JobAlertMailerPreview < ApplicationMailerPreview
    def new_jobs
      alert = JobAlert.new(id: 1, board_query: "level=entry&worktype=remote", user: build_user)
      jobs = [build_job(title: "Software Engineer, New Grad"), build_job(title: "Rails Apprentice", salary: nil)]
      render_email(JobAlertMailer.with(user: alert.user, alert:, jobs:).new_jobs)
    end
  end
end
