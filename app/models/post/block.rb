module Post::Block
  Prose = Data.define(:html) do
    def +(other) = with(html: html + other.html)
  end

  Repositories = Data.define(:names) do
    def +(other) = with(names: names + other.names)
  end

  Photo = Data.define(:url, :alt)

  Photos = Data.define(:photos) do
    def +(other) = with(photos: photos + other.photos)
  end

  Stat = Data.define(:value, :label)

  Stats = Data.define(:stats) do
    def self.parse(text)
      new(stats: text.lines(chomp: true).compact_blank.map { |line|
        value, label = line.split("|", 2).map(&:strip)
        Stat.new(value:, label: label.to_s)
      })
    end

    def +(other) = with(stats: stats + other.stats)
  end

  Clip = Data.define(:youtube_id, :start_second, :caption) do
    def self.from_url(url, caption: nil)
      youtube_id, start_second = YoutubeUrl.parse(url)
      new(youtube_id:, start_second:, caption: (caption unless caption == url)) if youtube_id
    end

    def video = Video.new(youtube_id:)

    def thumbnail_url = video.thumbnail_url

    def watch_url = video.watch_url(start_second:)

    def embed_url = video.embed_url(start_second:, autoplay: true)
  end

  Clips = Data.define(:clips) do
    def +(other) = with(clips: clips + other.clips)
  end
end
