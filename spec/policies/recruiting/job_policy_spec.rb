require "rails_helper"

describe Recruiting::JobPolicy do
  let_it_be(:recruiter) { create(:recruiter) }

  let(:user) { recruiter.user }
  let(:company) { recruiter.company }
  let(:context) { {user:} }
  let(:record) { build(:job, company:) }

  describe_rule :create? do
    succeed "for a job of the company"

    failed "for a job of another company" do
      let(:record) { build(:job) }
    end

    failed "for a removed recruiter" do
      before { recruiter.remove }
    end

    failed "for a removed recruiter and a job with no company" do
      let(:record) { build(:job, company: nil) }

      before { recruiter.remove }
    end

    failed "for an engineer" do
      let(:user) { create(:user) }
    end
  end

  describe "relation scope" do
    subject { policy.apply_scope(Job.all, type: :active_record_relation) }

    let_it_be(:job) { create(:job, company: recruiter.company) }

    before_all do
      create(:job)
      create(:job, :pending_review, company: recruiter.company)
      build(:job, company: nil).save!(validate: false)
    end

    it { is_expected.to contain_exactly(job) }

    it "is empty for a removed recruiter" do
      recruiter.remove

      is_expected.to be_empty
    end

    context "with an engineer" do
      let(:user) { create(:user) }

      it { is_expected.to be_empty }
    end
  end
end
