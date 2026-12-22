namespace :backups do
  desc "Copy the uploads that are not in the backup bucket yet"
  task save_uploads: :environment do
    puts "#{UploadsBackup.new.save} files copied to the backup"
  end

  desc "Copy the uploads that are missing on this server from the backup bucket"
  task restore_uploads: :environment do
    puts "#{UploadsBackup.new.restore} files restored"
  end
end
