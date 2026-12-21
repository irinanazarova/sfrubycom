FactoryBot.define do
  factory :video do
    sequence(:youtube_id) { "meetup-#{it.to_s.rjust(4, "0")}" }
    title { "SF Bay Area Ruby Meetup - February 2026" }
    recorded_on { Date.new(2026, 2, 26) }
    event

    trait :conference_talk do
      event { nil }
      conference
      title { "Fast Rails" }
    end

    trait :interview do
      event { nil }
      title { "Edward Kim (Gusto) - Startups on Rails" }
      series { "Startups on Rails" }
      presenter_name { "Edward Kim" }
      presenter_role { "Co-Founder & CTO" }
      interviewer_name { "Irina Nazarova" }
      description { "Scaling a Rails-built unicorn." }
    end

    trait :with_chapters do
      after(:create) do |video|
        create(:video_chapter, video:, start_second: 60)
        create(:video_chapter, video:, start_second: 1500)
      end
    end
  end

  factory :video_chapter, class: "Video::Chapter" do
    video
    talk { association :talk, event: video.event }
    start_second { 0 }
  end
end
