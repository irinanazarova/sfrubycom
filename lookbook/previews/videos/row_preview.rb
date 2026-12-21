module Videos
  class RowPreview < ApplicationViewComponentPreview
    self.default_preview_template = "videos/row_preview/default"

    # @!group States
    def meetup_talk_playing = render_with(row: meetup_row(0, "meetups"), playing: true)

    def open_mic_slot = render_with(row: meetup_row(1, "openmic"), playing: false)

    def full_recording = render_with(row: Video::Playlist::Row.new(video: recording, chapter: nil, category: "meetups"), playing: false)

    def conference_keynote
      speakers = [Talk::Speaker.new(person: Person.new(name: "Irina Nazarova"), company: Company.new(name: "Evil Martians"))]
      talk = Talk.new(title: "Why start a new company on Rails (and AI) today", kind: "keynote", speakers:)
      video = Video.new(youtube_id: "lsYyTPKoHEM", title: talk.title, recorded_on: Date.new(2026, 11, 10),
        conference: Conference.new(name: "San Francisco Ruby Conference 2026"))
      render_with(row: Video::Playlist::Row.new(video:, chapter: video.chapters.build(talk:), category: "keynotes"), playing: false)
    end

    def interview = render_with(row: Video::Playlist::Row.new(video: build_interview, chapter: nil, category: "studio"), playing: false)
    # @!endgroup

    private

    def recording = @recording ||= build_recording(talks: [
      ["Legacy Rails and the AI That Couldn't", ["Madison Sites"], "Order.co", 691],
      ["Hiring at Gusto", ["Edward Kim"], "Gusto", 3160]
    ])

    def meetup_row(index, category) = Video::Playlist::Row.new(video: recording, chapter: recording.chapters[index], category:)
  end
end
