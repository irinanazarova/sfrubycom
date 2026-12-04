FactoryBot.define do
  factory :event do
    sequence(:luma_id) { "evt-#{it}" }
    luma_url { "https://luma.com/#{luma_id}" }
    name { "SF Ruby Meetup" }
    starts_at { Time.zone.parse("2026-02-27 02:00 UTC") }
    ends_at { starts_at + 3.hours }
    time_zone { "America/Los_Angeles" }
    kind { "meetup" }
  end
end
