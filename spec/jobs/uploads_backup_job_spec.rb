require "rails_helper"

describe UploadsBackupJob do
  let(:uploads_backup) { instance_double(UploadsBackup, save: 2) }

  before { allow(UploadsBackup).to receive(:new).and_return(uploads_backup) }

  describe "#perform" do
    it "copies the new uploads" do
      BackupConfig.with(bucket: "sfruby-backups", access_key_id: "key", secret_access_key: "secret") { described_class.perform_now }

      expect(uploads_backup).to have_received(:save)
    end

    it "does nothing without the storage keys" do
      described_class.perform_now

      expect(uploads_backup).not_to have_received(:save)
    end
  end
end
