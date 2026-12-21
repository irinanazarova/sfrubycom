class Astro::TalkSummaries
  FILE = "src/content/talk-summaries.json"

  def initialize(astro:)
    @summaries = astro.read(FILE, export: "default")
  end

  def video(youtube_id) = @summaries["v:#{youtube_id}"]

  def recording(recording_id) = @summaries["r:#{recording_id}"]

  def chapter(recording_id, position) = @summaries["m:#{recording_id}:#{position}"]
end
