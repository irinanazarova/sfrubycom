require "rails_helper"

describe BackupConfig do
  let(:settings) { {bucket: "sfruby-backups", access_key_id: "key", secret_access_key: "secret"} }

  describe "#configured?" do
    it "needs the bucket and both keys" do
      expect(described_class.new(settings)).to be_configured
      settings.each_key { expect(described_class.new(settings.merge(it => nil))).not_to be_configured }
    end

    it "is off until the credentials have the keys" do
      expect(described_class.new).not_to be_configured
    end
  end
end
