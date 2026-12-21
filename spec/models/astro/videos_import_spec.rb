require "rails_helper"

describe Astro::VideosImport do
  subject(:import) { described_class.new(astro:) }

  let(:astro) { AstroData.new(root: Rails.root.join("spec/fixtures/astro")) }
  let!(:conference_2025) { create(:conference, year: 2025, starts_on: Date.new(2025, 11, 19), ends_on: Date.new(2025, 11, 21)) }
  let!(:conference_2026) { create(:conference, year: 2026, starts_on: Date.new(2026, 11, 10), ends_on: Date.new(2026, 11, 12)) }
  let!(:gusto) { create(:company, slug: "gusto", name: "Gusto") }

  before do
    create(:company, slug: "unicorn-co", name: "Unicorn Co", ruby_product: true)
    create(:company, slug: "sentry", name: "Sentry")
    create(:event, kind: "meetup", starts_at: Time.zone.parse("2026-02-27 02:00 UTC"), ends_at: Time.zone.parse("2026-02-27 05:00 UTC"))
    Astro::TalksImport.new(astro:).call
  end

  it "gives each 2025 talk and demo its video on the first day of the conference, in program order, with its summary" do
    import.call

    demo, talk = Talk.find_by!(slug: "unicorn_co-demo"), Talk.find_by!(slug: "fast-rails")
    expect(demo.video_chapter.video).to have_attributes(youtube_id: "lsYyTPKoHEM", conference: conference_2025, recorded_on: Date.new(2025, 11, 19), position: 0)
    expect(talk.video_chapter.video).to have_attributes(youtube_id: "fastRails01", position: 1, summary: "Ada Lovelace and Alan Turing make Rails fast.")
    expect(Company.find_by!(slug: "unicorn-co").demo_video).to eq(demo.video_chapter.video)
  end

  it "gives a 2026 talk its video by the speaker, after the opening words of its day, with the length of each" do
    import.call

    opening = Video.find_by!(youtube_id: "opening0001")
    expect(opening).to have_attributes(recorded_on: Date.new(2026, 11, 10), position: 0, presenter_name: "Amanda Kinney", talks: [], duration_seconds: 244)
    expect(opening.presenter_company.name).to eq("Evil Martians")
    expect(Talk.find_by!(slug: "2026-grace-hopper").video_chapter.video).to have_attributes(youtube_id: "graceKey001", position: 1, title: "Compilers for agents",
      duration_seconds: 1800)
  end

  it "dates an interview by its YouTube publish date, and skips a video with no date" do
    import.call

    expect(Video.find_by!(youtube_id: "E-NJ-NhY5dk")).to have_attributes(recorded_on: Date.new(2025, 7, 17), series: "Startups on Rails",
      presenter_name: "Edward Kim", presenter_role: "Co-Founder & CTO", presenter_company: gusto, interviewer_name: "Irina Nazarova")
    expect(Video.find_by!(youtube_id: "promo2025AA").recorded_on).to eq(Date.new(2025, 10, 1))
    expect(Video.exists?(youtube_id: "undated0001")).to be(false)
  end

  it "deletes a video that left the sources and keeps the meetup recordings" do
    gone = create(:video, :interview, youtube_id: "goneVideo01")

    import.call

    expect(Video.exists?(gone.id)).to be(false)
    expect(Video.exists?(youtube_id: "9-PWz9nbrT8")).to be(true)
  end

  it "leaves a meetup recording to the talks import when another source names the same video" do
    Video.find_by!(youtube_id: "9-PWz9nbrT8").update!(youtube_id: "fastRails01")

    import.call

    expect(Video.find_by!(youtube_id: "fastRails01")).to have_attributes(event: be_present, talks: have_attributes(size: 3))
  end

  it "can run again" do
    import.call

    expect { import.call }.not_to change { [Video.count, Video::Chapter.count, Company.count] }
  end
end
