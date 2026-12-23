module Mailers
  class RecruiterMailerPreview < ApplicationMailerPreview
    def join
      company = Company.new(name: "Gusto")
      render_email(RecruiterMailer.with(invitation: Invitation.new(code: "code", company:, expires_at: 30.days.from_now), email: "sam@example.com").join)
    end

    def job_added
      company = Company.new(name: "Gusto")
      job = build_job(company:, slug: "staff-gusto", ruby_requirement: "strongly_preferred").tap { it.id = 1 }
      render_email(RecruiterMailer.with(recruiter: Recruiter.new(company:, user: build_user(name: "Sam")), job:).job_added)
    end

    def summary
      company = Company.new(name: "Gusto", domains: [Company::Domain.new(domain: "example.com")])
      recruiter = Recruiter.new(id: 1, company:, user: build_user(name: "Sam", email: "sam@example.com"))
      candidates = [["Ada Lovelace", 1], ["Grace Hopper", 2]].map { |name, id| Introduction.new(id:, user: build_profile(name:).user, job_title: "Staff Software Engineer") }
      recruiter.define_singleton_method(:candidates_with_ids) { |_ids| candidates }
      render_email(RecruiterMailer.with(recruiter:, candidate_ids: [1, 2]).summary)
    end
  end
end
