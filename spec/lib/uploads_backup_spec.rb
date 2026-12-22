require "rails_helper"

describe UploadsBackup do
  let(:uploads) { ActiveStorage::Blob.service }
  let(:backup) { ActiveStorage::Service::DiskService.new(root: Dir.mktmpdir) }
  let(:uploads_backup) { described_class.new(uploads:, backup:) }
  let!(:blob) { ActiveStorage::Blob.create_and_upload!(io: StringIO.new("a logo"), filename: "logo.png") }

  after { FileUtils.remove_entry(backup.root) }

  describe "#save" do
    it "copies each upload once" do
      expect(uploads_backup.save).to eq(1)
      expect(backup.download(blob.key)).to eq("a logo")
      expect(uploads_backup.save).to eq(0)
    end

    it "keeps the copy of a file that was deleted from the site" do
      uploads_backup.save
      blob.purge

      uploads_backup.save

      expect(backup.exist?(blob.key)).to be(true)
    end

    it "reports a lost or a damaged file and copies the others" do
      lost = ActiveStorage::Blob.create_and_upload!(io: StringIO.new("lost"), filename: "lost.png")
      damaged = ActiveStorage::Blob.create_and_upload!(io: StringIO.new("damaged"), filename: "damaged.png")
      uploads.delete(lost.key)
      File.write(uploads.path_for(damaged.key), "garbage")
      allow(Rails.error).to receive(:report).and_call_original

      expect(uploads_backup.save).to eq(1)

      expect(Rails.error).to have_received(:report).with(ActiveStorage::FileNotFoundError, hash_including(context: hash_including(blob_id: lost.id)))
      expect(Rails.error).to have_received(:report).with(ActiveStorage::IntegrityError, hash_including(context: hash_including(blob_id: damaged.id)))
      expect(backup.exist?(damaged.key)).to be(false)
    end
  end

  describe "#restore" do
    it "brings back only the files that are missing" do
      uploads_backup.save
      uploads.delete(blob.key)

      expect(uploads_backup.restore).to eq(1)
      expect(blob.download).to eq("a logo")
      expect(uploads_backup.restore).to eq(0)
    end
  end
end
