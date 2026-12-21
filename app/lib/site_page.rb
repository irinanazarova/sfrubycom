SitePage = Data.define(:path) do
  def self.all
    @all ||= YAML.load_file(Rails.root.join("config/site_pages.yml"), symbolize_names: true).map { new(**it) }
  end
end
