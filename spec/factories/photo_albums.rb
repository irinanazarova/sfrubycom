FactoryBot.define do
  factory :photo_album do
    sequence(:slug) { "album-#{it}" }
    title { "Conference Film Roll" }
    description { "Film photography from SF Ruby Conference 2025" }
    photo_urls { %w[01 02].map { "https://photos.example.com/#{slug}/#{it}.jpg" } }
  end
end
