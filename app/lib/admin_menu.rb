class AdminMenu
  Group = Data.define(:name, :icon, :items, :folded) do
    def initialize(folded: false, **) = super

    def key = name.parameterize(separator: "_")
  end

  def self.groups
    @groups ||= YAML.load_file(Rails.root.join("config/admin_menu.yml"), symbolize_names: true).map { Group.new(**it) }
  end
end
