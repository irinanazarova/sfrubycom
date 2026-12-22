class JobAlertMailer < ApplicationMailer
  helper :jobs

  def new_jobs
    @alert = params.fetch(:alert)
    @jobs = params.fetch(:jobs)
    @unsubscription_url = job_alert_unsubscription_url(@alert.generate_token_for(:unsubscribe))

    headers["List-Unsubscribe"] = "<#{@unsubscription_url}>"
    headers["List-Unsubscribe-Post"] = "List-Unsubscribe=One-Click"
    mail(to: user.email, subject: t(".subject", count: @jobs.size, title: @jobs.first.title, company: @jobs.first.company.name))
  end
end
