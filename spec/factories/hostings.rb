FactoryBot.define do
  factory :hosting do
    transient do
      sequence(:email) { "host-#{it}@example.com" }
    end

    gathering factory: :event
    email_digest { EmailDigested.digest(email) }
  end
end
