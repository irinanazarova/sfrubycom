module Conference::Lineups
  class EntryPreview < ApplicationViewComponentPreview
    self.default_preview_template = "conference/lineups/entry_preview/default"

    # @!group States
    def keynote_with_socials
      talk = build_conference_talk(speaker: "Obie Fernandez", title: "Ruby & AI conversation", company: "Kickass Consulting", kind: "keynote",
        role: "Consultant/Fractional CTO", bio: "Ruby and Rails pioneer, and best-selling author of The Rails Way.",
        socials: ["https://github.com/obie", "https://x.com/obie", "https://bsky.app/profile/obie.bsky.social"])
      render_with(entry: Conference::Lineup::Entry.new(person: talk.speakers.first.person, appearances: talk.speakers))
    end

    def startup_demo_and_talk
      talk = build_conference_talk(speaker: "Carmine Paolino", title: "RubyLLM: One API, One Person, One Machine for AI", company: "Chatwithwork",
        role: "Founder and CEO", bio: "AI engineer and open source contributor.", socials: ["paolino.me", "https://x.com/paolino"])
      demo = Talk.new(slug: "chatwithwork-demo", title: "Chatwithwork Demo", kind: "demo", speakers: [Talk::Speaker.new(person: talk.speakers.first.person)])
      render_with(entry: Conference::Lineup::Entry.new(person: talk.speakers.first.person, appearances: [*talk.speakers, *demo.speakers]))
    end

    def name_only = render_with(entry: Conference::Lineup::Entry.new(person: Person.new(name: "Marco Roth", slug: "marco-roth"),
      appearances: [Talk::Speaker.new(talk: Talk.new(title: "Herb to ReActionView", kind: "talk"))]))

    def pixel_look
      talk = build_conference_talk(speaker: "Obie Fernandez", title: "Ruby & AI conversation", company: "Kickass Consulting", role: "Consultant/Fractional CTO", sprite: sample_sprite)
      render_with(entry: Conference::Lineup::Entry.new(person: talk.speakers.first.person, appearances: talk.speakers), look: "pixel")
    end
    # @!endgroup

    private

    def sample_sprite
      ActiveStorage::Blob.find_by(filename: "sample-sprite.png") ||
        ActiveStorage::Blob.create_and_upload!(io: Rails.public_path.join("logo8bit-mascot.png").open, filename: "sample-sprite.png")
    end
  end
end
