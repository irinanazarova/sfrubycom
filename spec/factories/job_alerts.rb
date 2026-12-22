FactoryBot.define do
  factory :job_mark do
    user
    job
    kind { "saved" }
  end

  factory :job_alert do
    user
    board_query { "level=entry" }
    covered_until { Time.zone.local(2026, 12, 1) }
  end
end
