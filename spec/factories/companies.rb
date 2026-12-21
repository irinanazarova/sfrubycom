FactoryBot.define do
  factory :company do
    sequence(:slug) { "company-#{it}" }
    name { slug.titleize }
    url { "https://#{slug}.example.com" }

    trait :startup do
      ruby_product { true }

      after(:create) { |company| create(:talk, kind: "demo", company:) }
      description { "Builds a product on Rails." }
    end

    trait :host do
      after(:create) do |company|
        create(:host_profile, company:)
        create(:event, host_company: company)
      end
    end

    trait :with_demo_video do
      after(:create) do |company|
        talk = company.demo_talks.first || create(:talk, kind: "demo", company:)
        create(:video_chapter, talk:, video: create(:video, :conference_talk, conference: talk.conference || create(:conference)))
      end
    end

    trait :with_logo do
      logo { Rack::Test::UploadedFile.new(Rails.root.join("spec/fixtures/images/pixel.jpeg"), "image/jpeg") }
    end

    trait :with_logo_on_dark do
      logo_on_dark { Rack::Test::UploadedFile.new(Rails.root.join("spec/fixtures/images/pixel.jpeg"), "image/jpeg") }
    end
  end
end
