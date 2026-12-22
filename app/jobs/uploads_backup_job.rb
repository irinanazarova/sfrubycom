class UploadsBackupJob < ApplicationJob
  queue_as :default

  def perform
    return unless BackupConfig.configured?

    Rails.logger.info("Uploads backup: #{UploadsBackup.new.save} new files copied")
  end
end
