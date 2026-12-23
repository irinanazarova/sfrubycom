FactoryBot.define do
  factory :user do
    email { Faker::Internet.unique.email }
    name { Faker::Name.name }

    trait :admin do
      admin { true }
    end

    trait :with_profile do
      transient do
        sequence(:handle) { "octocat-#{it}" }
      end

      profile { association(:user_profile, user: instance, handle:) }
    end
  end

  factory :user_profile, class: "User::Profile" do
    user
    sequence(:handle) { "rubyist-#{it}" }

    trait :published do
      published { true }
    end
  end

  factory :user_email, class: "User::Email" do
    user
    email { Faker::Internet.unique.email }
    confirmed_at { Time.zone.local(2026, 12, 1) }

    trait :unconfirmed do
      confirmed_at { nil }
    end
  end

  factory :invitation do
    trait :for_recruiter do
      audience { "recruiter" }
      company { association(:company_domain).company }
    end

    name { "Ada" }
  end
end
