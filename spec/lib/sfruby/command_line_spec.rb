require "rails_helper"
require "open3"
require Rails.root.join("lib/sfruby/command_line")

describe SFRuby::CommandLine do
  subject(:command_line) { described_class.new(stdout:, stderr:, stdin:, env:, credentials_path:, client:) }

  let(:stdout) { StringIO.new }
  let(:stderr) { StringIO.new }
  let(:stdin) { StringIO.new }
  let(:env) { {} }
  let(:directory) { Dir.mktmpdir("sfruby") }
  let(:credentials_path) { File.join(directory, "credentials.json") }
  let(:client) { instance_double(SFRuby::ApiClient) }

  after { FileUtils.rm_rf(directory) }

  describe "#run" do
    it "shows a record by its key and prints it as JSON" do
      allow(client).to receive(:get).with("companies/gusto%20inc").and_return({"slug" => "gusto"})

      expect(command_line.run(["show", "companies", "gusto inc"])).to eq(0)
      expect(JSON.parse(stdout.string)).to eq("slug" => "gusto")
    end

    it "lists the records whose attributes equal the values" do
      allow(client).to receive(:get).with("talks", {"kind" => "demo", "limit" => "5"}).and_return([])

      expect(command_line.run(%w[list talks kind=demo --limit=5])).to eq(0)
    end

    it "refuses an unknown option" do
      expect(command_line.run(%w[list talks --offest=5])).to eq(1)
      expect(stderr.string).to include("--limit=N or --offset=N: --offest=5")
    end

    it "refuses an option that the command does not take, and sends nothing" do
      expect(command_line.run(%w[update jobs rails-engineer-acme title=Lead --dry-run])).to eq(1)
      expect(stderr.string).to include("update takes no options: --dry-run")
    end

    it "reports a file that it cannot read" do
      expect(command_line.run(["update", "jobs", "rails-engineer-acme", "description=@#{Dir.tmpdir}"])).to eq(1)
      expect(stderr.string).to include("Is a directory")
    end

    it "explains how to send a text that starts with a bracket" do
      expect(command_line.run(["update", "jobs", "rails-engineer-acme", "title=[Urgent] Lead"])).to eq(1)
      expect(stderr.string).to include("ATTR=@path")
    end

    it "updates a record, reads a value from a file, and sets an empty value to null" do
      file = File.join(directory, "description.md").tap { File.write(it, "Payroll.") }
      allow(client).to receive(:patch).and_return({})

      command_line.run(["update", "companies", "gusto", "description=@#{file}", "news="])

      expect(client).to have_received(:patch).with("companies/gusto", {attributes: {"description" => "Payroll.", "news" => nil}})
    end

    it "reads a value that starts with a bracket as a JSON list" do
      allow(client).to receive(:patch).and_return({})

      command_line.run(["update", "jobs", "rails-engineer-acme", 'chips=["Backend","Hotwire"]'])

      expect(client).to have_received(:patch).with("jobs/rails-engineer-acme", {attributes: {"chips" => ["Backend", "Hotwire"]}})
    end

    it "prints the error of the server and fails" do
      allow(client).to receive(:post).and_raise(SFRuby::ApiClient::Error, "422 slug is invalid")

      expect(command_line.run(%w[create companies slug=Bad])).to eq(1)
      expect(stderr.string).to include("422 slug is invalid")
    end

    it "prints the usage for help, and fails for a missing argument" do
      expect(command_line.run(%w[help])).to eq(0)
      expect(stdout.string).to include("Usage: bin/sfruby")
      expect(command_line.run(%w[show companies])).to eq(1)
      expect(stderr.string).to include("Usage: bin/sfruby")
    end

    context "with no client" do
      let(:client) { nil }

      it "saves the login to a file only its owner can read, also when the token comes through a pipe" do
        File.write(credentials_path, "{}", perm: 0o644)
        stdin.string = "http://localhost:3000\nsfr_test\n"

        command_line.run(%w[login])

        expect(JSON.parse(File.read(credentials_path))).to eq("url" => "http://localhost:3000", "token" => "sfr_test")
        expect(File.stat(credentials_path).mode & 0o777).to eq(described_class::OWNER_ONLY_FILE_MODE)
      end

      it "asks for a login when there is none" do
        expect(command_line.run(%w[schema])).to eq(1)
        expect(stderr.string).to include("bin/sfruby login")
      end
    end
  end

  it "runs with the standard library only, without Rails or Bundler" do
    output, status = Bundler.with_unbundled_env { Open3.capture2e("ruby", "--disable-gems", "bin/sfruby", "help", chdir: Rails.root.to_s) }

    expect([output, status.success?]).to match([include("Usage: bin/sfruby"), true])
  end
end
