FactoryBot.define do
  factory :user do
    email { Faker::Internet.unique.email }
    name { Faker::Name.name }

    trait :admin do
      admin { true }
    end
  end
end
