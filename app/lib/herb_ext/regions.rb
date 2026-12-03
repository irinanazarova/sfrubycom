module HerbExt
  module Regions
    SIZE = 1_000

    def self.occurrences(*key) = Hash.new(Zlib.crc32(identity(key)) * SIZE)

    def self.identity(key)
      key.flatten.map { it.respond_to?(:to_key) ? ActionView::RecordIdentifier.dom_id(it) : it.to_s }.join(":")
    end
  end
end
