FactoryBot.define do
  factory :company do
    sequence(:slug) { "company-#{it}" }
    name { slug.titleize }
    url { "https://#{slug}.example.com" }

    trait :startup do
      startup { true }
      description { "Builds a product on Rails." }
    end

    trait :with_logo do
      startup_logo { Rack::Test::UploadedFile.new(Rails.root.join("spec/fixtures/images/pixel.jpeg"), "image/jpeg") }
    end
  end
end
