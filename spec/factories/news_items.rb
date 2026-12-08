FactoryBot.define do
  factory :news_item do
    sequence(:slug) { "news-#{it}" }
    published_on { Date.new(2026, 11, 1) }
    headline { "Gusto raises a Series F" }
    summary { "Gusto raised $200M at a $10B valuation. The round funds its payroll platform." }
    url { "https://news.example.com/#{slug}" }
    category { "funding" }
    source { "TechCrunch" }

    trait :with_reaction do
      after(:create) { it.reactions.create!(title: "Why it matters", author: "Ada Lovelace", url: "https://ada.example.com/#{it.slug}") }
    end
  end
end
