class RecruiterMailer < ApplicationMailer
  MAX_LISTED_CANDIDATES = 15

  def join
    @invitation = params.fetch(:invitation)
    @token = Auth::WorkAddressToken.generate(invitation: @invitation, email: params.fetch(:email))
    mail(to: params.fetch(:email), subject: t(".subject", company: @invitation.company.name))
  end

  def summary
    @recruiter = params.fetch(:recruiter)
    @candidates = params.fetch(:candidates)
    @listed_candidates = @candidates.first(MAX_LISTED_CANDIDATES)
    @unsubscription_url = recruiting_recruiter_unsubscription_url(@recruiter.generate_token_for(:unsubscribe))

    headers["List-Unsubscribe"] = "<#{@unsubscription_url}>"
    headers["List-Unsubscribe-Post"] = "List-Unsubscribe=One-Click"
    mail(to: @recruiter.work_address, subject: t(".subject", count: @candidates.size, name: @candidates.first.user.name, company: @recruiter.company.name))
  end
end
