class BackupVerificationJob < ApplicationJob
  DATABASE_PATH = "storage/production.sqlite3"

  queue_as :default
  retry_on SQLite3::BusyException, wait: 1.minute, attempts: 5

  def perform
    return unless BackupConfig.configured?

    Litestream.verify!(DATABASE_PATH)
  end
end
