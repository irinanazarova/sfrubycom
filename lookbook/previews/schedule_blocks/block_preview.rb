module ScheduleBlocks
  class BlockPreview < ApplicationViewComponentPreview
    layout "lookbook/archive_preview"
    self.default_preview_template = "schedule_blocks/block_preview/default"

    # @!group States
    def talks_with_conversation_group = render_with(block: build_schedule_block(kind: "talks", audience: "big_teams",
      talks: [
        build_conference_talk(speaker: "Vladimir Dementyev", title: "Ruby for AI and AI for Ruby", company: "Evil Martians", role: "Principal Backend Engineer",
          abstract: "What Ruby gives an agent, and what an agent gives Ruby.", bio: "Creator of AnyCable and TestProf.", socials: ["https://github.com/palkan", "https://x.com/palkan_tula"]),
        build_conference_talk(speaker: "Madison Sites", title: "The System Nobody Understood (Including AI)", company: "Order.co")
      ],
      group: {audience: "small_teams", title: "Startups and startup-minded engineers: getting to know each other", host_names: ["Amanda Kinney"]}))

    def keynote = render_with(block: build_schedule_block(kind: "keynote", audience: "everyone", starts: "9:10", ends: "9:45",
      talks: [build_conference_talk(speaker: "CJ Avilla", title: "Machine trust", company: "Anthropic", kind: "keynote", role: "Member of Technical Staff",
        abstract: "Most AI features are a chat box bolted onto the product. The good ones are woven through it.")]))

    def group_host_to_be_confirmed = render_with(block: build_schedule_block(kind: "talks", audience: "small_teams",
      talks: [build_conference_talk(speaker: "Travis Turner", title: "Got AI ontological shock?", company: "Evil Martians")],
      group: {audience: "big_teams", title: "Big teams: share your strategies for agentic coding", host_names: []}))

    def startup_demos = render_with(block: build_schedule_block(kind: "talks", track: "main",
      talks: ["Chatwithwork", "Bolt.new", "Cedarcode"].map { build_conference_talk(speaker: "#{it} Founder", title: "#{it} demo", company: it, kind: "demo") }))

    def talk_with_speaker_photo = render_with(block: build_schedule_block(kind: "talks", track: "blackbox",
      talks: [build_conference_talk(speaker: "Sarah Mei", title: "The Role of Software Design in an AI World", photo: sample_sprite)]))

    def pause_with_host = render_with(block: build_schedule_block(kind: "welcome", title: "Welcome words", host_name: "Amanda Kinney", starts: "9:00", ends: "9:10"))

    def lunch_with_note = render_with(block: build_schedule_block(kind: "lunch", title: "Lunch", starts: "11:55", ends: "13:15",
      description: "Coffee bean swap, Lobby. Bring a bag of beans you love."))

    def event_on_luma = render_with(block: build_schedule_block(kind: "event", title: "Hack Day at AngelList", starts: "10:00", ends: "16:00", audience: "everyone",
      location: "AngelList, 548 Market St", description: "Work on Ruby projects with fellow Rubyists.", url: "https://luma.com/hackday"))

    def event_with_details = render_with(block: build_schedule_block(kind: "event", title: "Ruby Retreat", starts: "18:00", ends: "21:00",
      url: "https://retreat.example.com"))
    # @!endgroup
  end
end
