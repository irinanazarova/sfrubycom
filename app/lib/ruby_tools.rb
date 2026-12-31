module RubyTools
  def self.urls = @urls ||= YAML.load_file(Rails.root.join("config/ruby_tools.yml"))

  def self.url(name) = urls.fetch(name)
end
