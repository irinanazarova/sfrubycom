module Videos
  class TalkCardPreview < ApplicationViewComponentPreview
    self.default_preview_template = "videos/talk_card_preview/default"

    # @!group States
    def keynote = render_with(video: build_talk_video("Why start a new company on Rails (and AI) today", speaker: "Irina Nazarova", company: "Evil Martians",
      kind: "keynote"))

    def talk_with_a_long_title = render_with(video: build_talk_video("Got AI ontological shock? No worries: UFOs, Theology, and the Rails Way",
      speaker: "Travis Turner", company: "Evil Martians", youtube_id: "VPd_YY-J14s", duration_seconds: 1862))

    def without_a_length_or_a_company = render_with(video: build_talk_video("Machine trust", speaker: "CJ Avilla", company: nil, youtube_id: "CVGV2U55ypY",
      duration_seconds: nil))
    # @!endgroup
  end
end
