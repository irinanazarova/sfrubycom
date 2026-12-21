FactoryBot.define do
  factory :sponsor_tier do
    conference
    sequence(:name) { "Tier #{it}" }
    job_board { true }
  end

  factory :sponsorship do
    sponsor_tier
    company
  end

  factory :sponsor_package do
    conference
    sequence(:name) { "Package #{it}" }
    price_usd { 10_000 }
    summary { "High visibility" }
    benefits { ["Up to 5 conference tickets", "3 SF Ruby job board postings"] }
  end
end
