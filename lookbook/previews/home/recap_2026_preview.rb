module Home
  class Recap2026Preview < ApplicationViewComponentPreview
    self.default_preview_template = "home/recap_2026_preview/default"

    # @!group States
    def two_days_of_talks = render_with(conference: build_conference(year: 2026, starts_on: Date.new(2026, 11, 10), ends_on: Date.new(2026, 11, 12)), videos: [
      build_talk_video("Why start a new company on Rails (and AI) today", speaker: "Irina Nazarova", company: "Evil Martians", kind: "keynote"),
      build_talk_video("Ruby for AI and AI for Ruby", speaker: "Vladimir Dementyev", company: "Evil Martians", youtube_id: "vZxMkzulpXg", duration_seconds: 2369),
      build_talk_video("The System Nobody Understood", speaker: "Madison Sites", company: "Order.co", youtube_id: "ReLofPq5c08", duration_seconds: 2086),
      build_talk_video("Solid Queue: two years on Rails", speaker: "Rosa Gutiérrez", company: "37signals", kind: "keynote", youtube_id: "7O0rBvLiFbc",
        recorded_on: Date.new(2026, 11, 11), duration_seconds: 1500)
    ])
    # @!endgroup
  end
end
