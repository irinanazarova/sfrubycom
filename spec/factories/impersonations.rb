FactoryBot.define do
  factory :impersonation do
    user
    organizer factory: [:user, :admin]
  end
end
