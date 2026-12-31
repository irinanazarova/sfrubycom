FactoryBot.define do
  factory :proposal do
    user
    speaker_name { "Ada Lovelace" }
    title { "Three minutes of CI" }
    description { "Our test suite took 22 minutes. Now it takes 3." }
    duration_minutes { 20 }
    open_to_later_dates { true }

    trait :withdrawn do
      withdrawn_at { Time.current }
    end
  end

  factory :proposal_draft, class: "Proposal::Draft" do
    content { {speaker_name: "Ada Lovelace", title: "Three minutes of CI", description: "Now it takes 3.", duration_minutes: "20", open_to_later_dates: "1"} }
  end
end
