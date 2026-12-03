namespace :design do
  desc "Write app/assets/stylesheets/palette.css from config/palette.yml"
  task palette: :environment do
    palette = YAML.load_file(Rails.root.join("config/palette.yml"))

    lines = palette.flat_map do |name, value|
      next ["    --color-#{name}: #{Oklch.from_hex(value)};"] if value.is_a?(String)

      value.map { |step, hex| "    --color-#{name}-#{step}: #{Oklch.from_hex(hex)};" }
    end

    css = <<~CSS
      @layer theme {
        :root {
      #{lines.join("\n")}
        }
      }
    CSS

    Rails.root.join("app/assets/stylesheets/palette.css").write(css)
    $stdout.puts "### Wrote #{lines.size} colors to app/assets/stylesheets/palette.css"
  end
end
