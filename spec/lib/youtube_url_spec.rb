require "rails_helper"

describe YoutubeUrl do
  describe ".parse" do
    {
      "https://www.youtube.com/watch?v=8YZKBtf2a_w" => ["8YZKBtf2a_w", 0],
      "https://www.youtube.com/watch?v=8YZKBtf2a_w&t=409s" => ["8YZKBtf2a_w", 409],
      "https://youtu.be/8YZKBtf2a_w?t=409" => ["8YZKBtf2a_w", 409],
      "https://www.youtube.com/@sfruby" => nil,
      "https://example.com/watch?v=8YZKBtf2a_w" => nil,
      "https://bad host/" => nil
    }.each do |url, parsed|
      specify "#{url} is #{parsed.inspect}" do
        expect(described_class.parse(url)).to eq(parsed)
      end
    end
  end
end
