require "rails_helper"

describe Company::Domain do
  it "refuses public mail, which anyone can have" do
    expect(build(:company_domain, domain: " @Gmail.com ").tap(&:validate).errors).to be_of_kind(:domain, :exclusion)
  end
end
