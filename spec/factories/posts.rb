FactoryBot.define do
  factory :post do
    sequence(:title) { "Meetup notes #{it}" }
    summary { "What we learned at the meetup." }
    body { "Thank you for coming!" }
    author { association :person }
    published_at { Time.zone.local(2026, 12, 1) }

    trait :draft do
      published_at { nil }
    end
  end

  factory :blog_subscription do
    email { Faker::Internet.unique.email }
  end

  factory :repository do
    sequence(:full_name) { "rubyist/gem-#{it}" }
    description { "A useful gem" }
    language { "Ruby" }
    stars_count { 1200 }
    synced_at { Time.current }
  end
end
