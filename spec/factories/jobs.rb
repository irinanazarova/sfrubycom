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

    trait :proposed_by_scan do
      status { "pending_review" }
      sequence(:board_posting_id) { (700 + it).to_s }
      url { "https://job-boards.greenhouse.io/#{company.slug.delete("-")}/jobs/#{board_posting_id}" }
      employment_type { nil }
      description { nil }
      chips { [] }
    end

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
