FactoryBot.define do
  factory :company_domain, class: "Company::Domain" do
    company
    domain { "#{company.slug}.example" }
  end

  factory :recruiter do
    company { association(:company_domain).company }
    user { association(:user, audience: "recruiter", email: "#{SecureRandom.hex(4)}@#{company.domains.first.domain}") }
    covered_until { Time.zone.local(2026, 12, 1) }
  end
end
