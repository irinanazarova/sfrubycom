class RecruiterMailer < ApplicationMailer
  MAX_LISTED_CANDIDATES = 15

  def join
    @invitation = params.fetch(:invitation)
    @token = Auth::WorkAddressToken.generate(invitation: @invitation, email: params.fetch(:email))
    mail(to: params.fetch(:email), subject: t(".subject", company: @invitation.company.name))
  end

  def job_added
    @recruiter = params.fetch(:recruiter)
    @job = params.fetch(:job)
    mail(to: User.admins.pluck(:email), subject: t(".subject", company: @recruiter.company.name, title: @job.title))
  end

  def summary
    @recruiter = params.fetch(:recruiter)
    @candidates = @recruiter.candidates_with_ids(params.fetch(:candidate_ids))
    return if @candidates.empty? || !@recruiter.active?

    @listed_candidates = @candidates.first(MAX_LISTED_CANDIDATES)
    @unsubscription_url = recruiting_recruiter_unsubscription_url(@recruiter.generate_token_for(:unsubscribe))

    allow_one_click_unsubscribe(@unsubscription_url)
    mail(to: @recruiter.work_address, subject: t(".subject", count: @candidates.size, name: @candidates.first.user.name, company: @recruiter.company.name))
  end
end
