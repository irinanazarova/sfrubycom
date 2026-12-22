require "rails_helper"

describe YoutubeUrl do
  describe ".parse" do
    {
      "https://www.youtube.com/watch?v=8YZKBtf2a_w" => ["8YZKBtf2a_w", 0],
      "https://www.youtube.com/watch?v=8YZKBtf2a_w&t=409s" => ["8YZKBtf2a_w", 409],
      "https://www.youtube.com/watch?v=8YZKBtf2a_w&t=1h2m3s" => ["8YZKBtf2a_w", 3723],
      "https://www.youtube.com/watch?v=8YZKBtf2a_w&t=soon" => ["8YZKBtf2a_w", 0],
      "https://youtu.be/8YZKBtf2a_w?t=409" => ["8YZKBtf2a_w", 409],
      "https://youtu.be/8YZKBtf2a_w?t=1&t=2" => ["8YZKBtf2a_w", 2],
      "https://www.youtube.com/live/8YZKBtf2a_w?t=9" => ["8YZKBtf2a_w", 9],
      "https://www.youtube.com/@sfruby" => nil,
      "https://example.com/watch?v=8YZKBtf2a_w" => nil,
      "https://bad host/" => nil
    }.each do |url, parsed|
      specify "#{url} is #{parsed.inspect}" do
        expect(described_class.parse(url)).to eq(parsed && described_class::Location.new(*parsed))
      end
    end
  end
end
