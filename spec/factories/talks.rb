FactoryBot.define do
  factory :person do
    sequence(:name) { "Speaker #{it}" }
    slug { name.parameterize }
  end

  factory :talk do
    sequence(:slug) { "talk-#{it}" }
    title { "Fast Rails" }
    kind { "talk" }
    event
  end
end
