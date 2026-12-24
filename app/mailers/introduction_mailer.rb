class IntroductionMailer < ApplicationMailer
  TALKS_SHOWN = 3

  before_action { @introduction = params.fetch(:introduction) }
  before_action { @user = @introduction.user }
  before_action { @headline_and_location = [user.profile&.headline, user.profile&.location].compact.join(", ") }

  def requested
    mail(to: User.admins.pluck(:email), subject: t(".subject", name: user.name, company: @introduction.company.name))
  end

  def introduction
    @organizer = params.fetch(:organizer)
    @talks = user.profile.talks_newest_first.first(TALKS_SHOWN)
    @gatherings_count = @introduction.shared_gatherings.size
    both = [@introduction.company_contact_email, @introduction.contact_email]
    mail(to: both, reply_to: both, subject: t(".subject", name: user.name, company: @introduction.company.name))
  end

  def passed_on_to_cabinet
    mail(to: user.email, subject: t(".subject", company: @introduction.company.name))
  end

  def declined
    mail(to: user.email, reply_to: CommunityConfig.contact_email, subject: t(".subject", company: @introduction.company.name))
  end

  def outcome_request
    mail(to: user.email, subject: t(".subject", company: @introduction.company.name))
  end
end
