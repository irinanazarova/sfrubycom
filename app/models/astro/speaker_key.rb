module Astro::SpeakerKey
  def self.for(name)
    tokens = I18n.transliterate(name.to_s.gsub(/\([^)]*\)/, " ")).downcase.gsub(/[^a-z\s]/, " ").split
    [tokens.first, tokens.last].compact.uniq.join("-")
  end
end
