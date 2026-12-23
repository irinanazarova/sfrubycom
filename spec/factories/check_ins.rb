FactoryBot.define do
  factory :check_in do
    transient do
      sequence(:email) { "guest-#{it}@example.com" }
    end

    gathering factory: :event
    email_digest { EmailMatchable.digest(email) }
    checked_in_at { Time.zone.local(2026, 2, 26, 18, 30) }
  end
end
