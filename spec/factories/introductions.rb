FactoryBot.define do
  factory :introduction do
    user { association(:user, :with_profile) }
    job
    note { "I moved a large Rails app to Hotwire." }
    contact_email { user.email }

    before(:create) { it.user.profile.update!(headline: "Senior Rails engineer") }

    trait :passed_on do
      status { "passed_on" }
      company_contact_email { "recruiter@example.com" }
      passed_on_at { Time.zone.local(2026, 12, 1) }
    end
  end
end
