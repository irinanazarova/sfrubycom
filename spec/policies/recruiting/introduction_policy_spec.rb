require "rails_helper"

describe Recruiting::IntroductionPolicy do
  subject { policy.apply_scope(Introduction.all, type: :active_record_relation) }

  let(:recruiter) { create(:recruiter) }
  let(:user) { recruiter.user }
  let(:job) { create(:job, company: recruiter.company) }
  let(:context) { {user:} }
  let!(:candidate) { create(:introduction, :in_cabinet, job:) }

  before do
    create(:introduction, :in_cabinet)
    create(:introduction, :passed_on, job:)
    create(:introduction, job:)
  end

  it "gives the introductions in the cabinet of the company" do
    is_expected.to contain_exactly(candidate)
  end

  it "gives nothing to a removed recruiter" do
    recruiter.remove

    is_expected.to be_empty
  end

  it "gives nothing to a recruiter whose company lost its domain" do
    recruiter.company.domains.sole.destroy!
    user.reload

    is_expected.to be_empty
  end

  context "with an engineer" do
    let(:user) { create(:user) }

    it { is_expected.to be_empty }
  end
end
