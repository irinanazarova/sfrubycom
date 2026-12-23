require "rails_helper"

describe Post::Document do
  subject(:document) { described_class.new(markdown) }

  let(:markdown) { "" }

  describe "#sections" do
    let(:markdown) do
      <<~MD
        Hello!

        ## The *cheapest* language

        Look:

        https://github.com/crmne/ruby_llm

        https://github.com/activeagents/activeagent

        [Jono's talk](https://youtu.be/8YZKBtf2a_w?t=3080)

        ```stats
        11 | meetups
        8 | hosts
        ```

        ![Us](https://photos.example.com/1.jpg)
      MD
    end

    it "starts at each second-level heading" do
      expect(document.sections.map(&:title)).to eq([nil, "The cheapest language"])
      expect(document.sections.last.anchor).to eq("the-cheapest-language")
    end

    it "turns a link, a stats block and an image alone on their lines into blocks, and joins neighbors" do
      _prose, repositories, clips, stats, photos = document.sections.last.blocks

      expect(repositories.names).to eq(%w[crmne/ruby_llm activeagents/activeagent])
      expect(clips.clips.sole).to have_attributes(youtube_id: "8YZKBtf2a_w", start_second: 3080, caption: "Jono’s talk")
      expect(stats.stats.map(&:to_h)).to eq([{value: "11", label: "meetups"}, {value: "8", label: "hosts"}])
      expect(photos.photos.sole).to have_attributes(url: "https://photos.example.com/1.jpg", alt: "Us")
    end
  end

  describe "#blocks" do
    let(:markdown) { "We love [RubyLLM](https://github.com/crmne/ruby_llm) here. <script>alert(1)</script>" }

    it "keeps a link inside a sentence in the sentence, and drops raw HTML" do
      expect(document.blocks.sole.html).to include(%(<a href="https://github.com/crmne/ruby_llm">RubyLLM</a>))
      expect(document.blocks.sole.html).not_to include("<script")
    end
  end

  describe "#blocks with a script in an image" do
    let(:markdown) { "![x](javascript:alert(1))" }

    specify { expect(document.blocks.sole.html).not_to include("javascript:") }
  end

  describe "#repository_names" do
    let(:markdown) { "See [it](https://github.com/crmne/ruby_llm).\n\nhttps://github.com/CRMNE/ruby_llm\n\nAnd [Herb](https://github.com/marcoroth/herb)." }

    it "names each repository once, and tells which ones have no card" do
      expect(document.repository_names).to eq(%w[crmne/ruby_llm marcoroth/herb])
      expect(document.repository_names_without_card).to eq(%w[marcoroth/herb])
    end
  end

  describe "#first_clip_of_video?" do
    let(:markdown) { "https://youtu.be/8YZKBtf2a_w\n\nhttps://youtu.be/8YZKBtf2a_w?t=60\n\nhttps://youtu.be/lsYyTPKoHEM" }

    specify { expect(document.clips.map { document.first_clip_of_video?(it) }).to eq([true, false, true]) }
  end

  describe "#to_html with letters outside ASCII" do
    let(:markdown) { "[a](/é) ![Us](/us.jpg)" }

    it "keeps the document as it is" do
      expect(document.to_html(base_url: "https://sfruby.com/")).to include("https://sfruby.com/%C3%A9")
      expect(document.blocks.sole.html).to include('href="/%C3%A9"')
    end
  end

  describe "#to_html" do
    let(:markdown) { "[Jobs](/jobs) ![Us](/us.jpg) [Out](https://example.com)" }

    it "makes the addresses absolute, for feed readers" do
      expect(document.to_html(base_url: "https://sfruby.com/")).to include('href="https://sfruby.com/jobs"', 'src="https://sfruby.com/us.jpg"', 'href="https://example.com"')
    end
  end

  describe "#video_cover?" do
    it "is true only when the cover comes from a video" do
      video = "[Talk](https://youtu.be/8YZKBtf2a_w)"

      expect(described_class.new(video)).to be_video_cover
      expect(described_class.new("#{video}\n\n![Us](/us.jpg)")).not_to be_video_cover
      expect(described_class.new("Hello")).not_to be_video_cover
    end
  end
end
