require "rails_helper"

describe BackupVerificationJob do
  before { allow(Litestream).to receive(:verify!) }

  describe "#perform" do
    around { |example| BackupConfig.with(bucket: "sfruby-backups", access_key_id: "key", secret_access_key: "secret", &example) }

    it "verifies the production database that Litestream copies" do
      described_class.perform_now

      expect(Litestream).to have_received(:verify!).with(YAML.load_file("config/litestream.yml")["dbs"].sole["path"])
      expect(described_class::DATABASE_PATH).to eq(ActiveRecord::Base.configurations.configs_for(env_name: "production", name: "primary").database)
    end

    it "fails when the backup is not good, so that the job shows as failed" do
      allow(Litestream).to receive(:verify!).and_raise(Litestream::VerificationFailure)

      expect { described_class.perform_now }.to raise_error(Litestream::VerificationFailure)
    end

    it "tries again when the database is busy" do
      allow(Litestream).to receive(:verify!).and_raise(SQLite3::BusyException)

      expect { described_class.perform_now }.to have_enqueued_job(described_class)
    end
  end

  it "does nothing without the storage keys" do
    described_class.perform_now

    expect(Litestream).not_to have_received(:verify!)
  end
end
