class UploadsBackup
  UNREADABLE_FILE_ERRORS = [ActiveStorage::FileNotFoundError, ActiveStorage::IntegrityError].freeze

  def initialize(uploads: ActiveStorage::Blob.service, backup: ActiveStorage::Blob.services.fetch(:uploads_backup))
    @uploads = uploads
    @backup = backup
  end

  def save = copy_missing(from: uploads, to: backup)

  def restore = copy_missing(from: backup, to: uploads)

  private

  attr_reader :uploads, :backup

  def copy_missing(from:, to:)
    ActiveStorage::Blob.find_each.count do |blob|
      next if to.exist?(blob.key)

      Rails.error.handle(*UNREADABLE_FILE_ERRORS, context: {blob_id: blob.id}) do
        from.open(blob.key, checksum: blob.checksum) { to.upload(blob.key, it, checksum: blob.checksum) }
        true
      end
    end
  end
end
