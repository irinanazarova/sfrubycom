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
  end
end
