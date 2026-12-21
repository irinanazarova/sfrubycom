FactoryBot.define do
  factory :conference_team, class: "Conference::Team" do
    conference
    company
    attendees_count { 2 }

    transient do
      people_with_cards { 0 }
    end

    after(:create) { |team, context| create_list(:cloud_card, context.people_with_cards, team:) }
  end

  factory :cloud_card do
    association :team, factory: :conference_team
    sequence(:person_name) { "Attendee #{it}" }
    sequence(:url) { "https://clouds.sfruby.com/e/2026-bits/attendee-#{it}" }

    trait :with_sprite do
      sprite { Rack::Test::UploadedFile.new(Rails.root.join("spec/fixtures/images/pixel.jpeg"), "image/jpeg") }
    end
  end
end
