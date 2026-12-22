module JobBoards
  WEB_URL = %r{\Ahttps?://\S+\z}

  def self.reader(kind) = const_get(kind.to_s.camelize)
end
