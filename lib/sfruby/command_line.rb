require "fileutils"
require "io/console"
require "json"
require "uri"
require_relative "api_client"

module SFRuby
  class CommandLine
    UsageError = Class.new(StandardError)

    DEFAULT_URL = "https://sfruby-rails.fly.dev"
    CREDENTIALS_PATH = File.join(Dir.home, ".config", "sfruby", "credentials.json")
    OWNER_ONLY_FILE_MODE = 0o600
    FILE_VALUE = /\A@(?<path>.+)\z/
    LIST_VALUE_START = "["
    QUERY_OPTIONS = %w[limit offset].freeze

    USAGE = <<~TEXT
      Usage: bin/sfruby COMMAND [ARGS]

        help                                Show this text
        login                               Save the site URL and your API token (an organizer issues tokens in /admin, API tokens)
        schema                              Show each resource with its key, actions and attributes
        list RESOURCE [ATTR=VALUE ...]      Show the records that have these values (--limit=N, at most 500; --offset=N)
        show RESOURCE KEY                   Show one record by its key (a slug, a year or an id; see schema)
        create RESOURCE ATTR=VALUE ...      Create a record
        update RESOURCE KEY ATTR=VALUE ...  Change attributes of a record
        history RESOURCE KEY                Show the changes made through the API, newest first

      ATTR=@path sets the attribute to the text of the file at path. ATTR= sets it to null.
      ATTR='["A","B"]' sets a list attribute (a JSON array), such as the chips of a job.
      SFRUBY_URL and SFRUBY_TOKEN replace the saved login.
      Until a part of the site moves from Astro, the next Astro import overwrites the records that it writes.

      Examples:
        bin/sfruby show companies gusto
        bin/sfruby update companies gusto industry=Fintech description=@gusto.md
        bin/sfruby create company_aliases name="Gusto, Inc." company_id=12
        bin/sfruby update jobs staff-engineer-gusto chips='["Backend","Payments"]'
    TEXT

    def initialize(stdout: $stdout, stderr: $stderr, stdin: $stdin, env: ENV, credentials_path: CREDENTIALS_PATH, client: nil)
      @stdout, @stderr, @stdin, @env = stdout, stderr, stdin, env
      @credentials_path = credentials_path
      @client = client
    end

    def run(argv)
      command, *args = argv
      options, args = args.partition { it.start_with?("--") }
      raise UsageError, "#{command} takes no options: #{options.join(" ")}" if options.any? && command != "list"

      case [command, args.size]
      in ["help", 0] | [nil, 0] then @stdout.puts USAGE
      in ["login", 0] then login
      in ["schema", 0] then print_json client.get("schema")
      in ["list", 1..] then print_json client.get(args.first, attributes(args.drop(1)).merge(query_options(options)))
      in ["show", 2] then print_json client.get(record_path(*args))
      in ["create", 2..] then print_json client.post(args.first, {attributes: attributes(args.drop(1))})
      in ["update", 3..] then print_json client.patch(record_path(*args.first(2)), {attributes: attributes(args.drop(2))})
      in ["history", 2] then print_json client.get("#{record_path(*args)}/revisions")
      else
        @stderr.puts USAGE
        return 1
      end
      0
    rescue ApiClient::Error, UsageError, SystemCallError => e
      @stderr.puts e.message
      1
    end

    private

    def client
      @client ||= ApiClient.new(url: credentials.fetch("url"), token: credentials.fetch("token"))
    rescue KeyError
      raise UsageError, "No API token. Run bin/sfruby login, or set SFRUBY_TOKEN."
    end

    def credentials
      saved = File.exist?(@credentials_path) ? JSON.parse(File.read(@credentials_path)) : {}
      overrides = {"url" => @env["SFRUBY_URL"], "token" => @env["SFRUBY_TOKEN"]}.compact
      {"url" => DEFAULT_URL}.merge(saved, overrides)
    end

    def login
      @stderr.print "Site URL [#{DEFAULT_URL}]: "
      url = @stdin.gets.to_s.strip
      @stderr.print "API token: "
      token = read_secret.to_s.strip
      @stderr.puts
      raise UsageError, "No token given" if token.empty?

      FileUtils.mkdir_p(File.dirname(@credentials_path))
      File.write(@credentials_path, JSON.generate({url: url.empty? ? DEFAULT_URL : url, token:}), perm: OWNER_ONLY_FILE_MODE)
      File.chmod(OWNER_ONLY_FILE_MODE, @credentials_path)
      @stderr.puts "Saved to #{@credentials_path}"
    end

    def read_secret = @stdin.tty? ? @stdin.noecho(&:gets) : @stdin.gets

    def attributes(pairs)
      pairs.to_h do |pair|
        name, value = pair.split("=", 2)
        raise UsageError, "Write attributes as ATTR=VALUE: #{pair}" if value.nil?

        [name, value_of(value)]
      end
    end

    def value_of(value)
      return if value.empty?
      return list_of(value) if value.start_with?(LIST_VALUE_START)

      file = FILE_VALUE.match(value)
      file ? File.read(file[:path]).chomp : value
    end

    def list_of(value)
      JSON.parse(value)
    rescue JSON::ParserError
      raise UsageError, "Not a JSON list: #{value}. For a text that starts with [, write it to a file and pass ATTR=@path"
    end

    def query_options(options)
      options.to_h do |option|
        name, value = option.delete_prefix("--").split("=", 2)
        raise UsageError, "Write options as --limit=N or --offset=N: #{option}" unless QUERY_OPTIONS.include?(name) && value

        [name, value]
      end
    end

    def record_path(resource, key) = "#{resource}/#{URI.encode_uri_component(key)}"

    def print_json(value) = @stdout.puts(JSON.pretty_generate(value))
  end
end
