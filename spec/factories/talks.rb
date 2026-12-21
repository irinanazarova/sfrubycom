FactoryBot.define do
  factory :person do
    sequence(:name) { "Speaker #{it}" }
    slug { name.parameterize }

    trait :with_photo do
      photo { Rack::Test::UploadedFile.new(Rails.root.join("spec/fixtures/images/pixel.jpeg"), "image/jpeg") }
    end
  end

  factory :talk do
    sequence(:slug) { "talk-#{it}" }
    title { "Fast Rails" }
    kind { "talk" }
    event
  end

  factory :talk_speaker, class: "Talk::Speaker" do
    talk
    person

    trait :with_sprite do
      sprite { Rack::Test::UploadedFile.new(Rails.root.join("spec/fixtures/images/pixel.jpeg"), "image/jpeg") }
    end

    trait :with_share_card do
      share_card { Rack::Test::UploadedFile.new(Rails.root.join("spec/fixtures/images/pixel.jpeg"), "image/jpeg") }
    end
  end
end
