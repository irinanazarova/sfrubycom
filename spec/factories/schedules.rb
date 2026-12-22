FactoryBot.define do
  factory :conference_day, class: "Conference::Day" do
    conference
    date { conference.starts_on }
    theme { "AI-heavy" }
    tagline { "Agents in production, and the Ruby tooling for them." }
  end

  factory :schedule_block do
    conference
    kind { "talks" }
    starts_at { ActiveSupport::TimeZone[conference.time_zone].local(conference.year, conference.starts_on.month, conference.starts_on.day, 10) }
    ends_at { starts_at + 1.hour }

    trait :pause do
      kind { "break" }
      title { "Break" }
    end

    trait :event do
      kind { "event" }
      title { "Hack Day" }
      location { "AngelList, 548 Market St" }
      url { "https://luma.com/hackday" }
    end

    trait :with_talk do
      after(:create) do |block|
        talk = create(:talk, event: nil, conference: block.conference)
        create(:talk_speaker, talk:, company: create(:company))
        create(:schedule_block_slot, schedule_block: block, talk:)
      end
    end
  end

  factory :schedule_block_slot, class: "ScheduleBlock::Slot" do
    schedule_block
    talk { association :talk, event: nil, conference: schedule_block.conference }
    starts_at { schedule_block.starts_at }
    position { 0 }
  end

  factory :conversation_group do
    schedule_block
    audience { "small_teams" }
    title { "Startups: getting to know each other" }
    host_names { ["Amanda Kinney"] }
  end

  factory :conference_crew_member, class: "Conference::CrewMember" do
    conference
    person
    role { "volunteer" }
    cloud_card_url { "https://cloud.example.com/#{person.slug}" }

    trait :with_sprite do
      sprite { Rack::Test::UploadedFile.new(Rails.root.join("spec/fixtures/images/pixel.jpeg"), "image/jpeg") }
    end
  end
end
