module ActionDispatch
  module SystemTesting
    def self.rotate_screenshots(ttl: 1.hour)
      screenshots_dir = Capybara.save_path.presence || "tmp/screenshots"
      return unless File.directory?(screenshots_dir)

      drop_older = ttl.ago

      Dir.each_child(screenshots_dir) do |path|
        path = File.join(screenshots_dir, path)

        next if File.ctime(path) > drop_older

        File.delete(path)
      end
    end
  end
end
