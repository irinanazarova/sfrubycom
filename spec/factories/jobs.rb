FactoryBot.define do
  factory :job do
    company
    sequence(:slug) { "job-#{it}" }
    title { "Software Engineer" }
    location { "Remote (US)" }
    employment_type { "Full-time" }
    salary { "$150K - $200K" }
    description { "Builds Rails features." }
    chips { ["Backend"] }
    url { "https://jobs.example.com/#{slug}" }
    posted_on { Date.new(2026, 11, 1) }
    status { "live" }

    trait :pending_review do
      status { "pending_review" }
    end

    trait :held do
      status { "held" }
      hold_reason { "Series D, not a sponsor or host" }
    end

    trait :archived do
      status { "archived" }
      archived_at { Time.zone.local(2026, 11, 3) }
      archive_reason { "The posting closed" }
    end
  end
end
