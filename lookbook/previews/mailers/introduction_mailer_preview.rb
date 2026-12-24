module Mailers
  class IntroductionMailerPreview < ApplicationMailerPreview
    def requested = render_email(IntroductionMailer.with(introduction: build_introduction).requested)

    def introduction = render_email(IntroductionMailer.with(introduction: build_introduction, organizer: build_user(name: "Olga")).introduction)

    def passed_on_to_cabinet = render_email(IntroductionMailer.with(introduction: build_introduction).passed_on_to_cabinet)

    def declined = render_email(IntroductionMailer.with(introduction: build_introduction).declined)

    def outcome_request = render_email(IntroductionMailer.with(introduction: build_introduction).outcome_request)

    private

    def build_introduction
      Introduction.new(id: 1, user: build_profile(published: true).user, company: Company.new(name: "Gusto"), job_title: "Staff Software Engineer, Payroll Platform",
        note: "I moved a 10-year-old Rails app to Hotwire.\n\nYour payroll team does the same now, and I would love to help.",
        contact_email: "ada@example.com", company_contact_email: "sam@example.com")
    end
  end
end
