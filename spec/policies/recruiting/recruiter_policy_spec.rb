require "rails_helper"

describe Recruiting::RecruiterPolicy do
  let(:record) { create(:recruiter) }
  let(:context) { {user: record.user} }

  describe_rule :manage? do
    succeed "for one's own record"

    failed "after the recruiter was removed" do
      before { record.remove }
    end

    failed "for the record of a colleague" do
      let(:context) { {user: create(:recruiter, company: record.company).user} }
    end
  end
end
