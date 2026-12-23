FactoryBot.define do
  factory :feedback do
    user
    kind { "problem" }
    message { "The filter for remote jobs is hard to find." }
  end

  factory :feedback_theme do
    sequence(:title) { "Need #{it}" }
  end
end
