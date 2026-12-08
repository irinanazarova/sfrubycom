module Meetups
  class RecordingPreview < ApplicationViewComponentPreview
    self.default_preview_template = "meetups/recording_preview/default"

    # @!group States
    def talks_with_companies = render_with(video: build_recording(talks: [
      ["Autoloading in Rails, GoodJob", ["Ben Sheldon"], "GitHub", 275],
      ["Community Announcements", ["Adarsh Pandit", "Marco Roth"], nil, 1606],
      ["Rails on WASM and in a Browser", ["Vladimir Dementyev"], "Evil Martians", 4291],
      ["Lightning Round", ["Irina Nazarova"], "Evil Martians", nil]
    ]))

    def one_talk = render_with(video: build_recording(title: "SF Ruby & Elixir Special - June 2025", host: "PlanetScale",
      talks: [["Elixir for Rubyists", ["José Valim"], "Dashbit", 0]]))
    # @!endgroup
  end
end
