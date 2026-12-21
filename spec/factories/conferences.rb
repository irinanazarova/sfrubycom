FactoryBot.define do
  factory :conference do
    sequence(:year) { 2030 + it }
    name { "San Francisco Ruby Conference #{year}" }
    starts_on { Date.new(year, 9, 9) }
    ends_on { starts_on }
    venue { "SFJAZZ" }
    luma_url { "https://luma.com/sfrubyconf#{year}" }
  end

  factory :ticket_tier do
    conference
    sequence(:name) { "Tier #{it}" }
    price_usd { 199 }
  end
end
