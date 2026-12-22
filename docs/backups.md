# Backups

The production database and the uploads are on one Fly volume. Fly makes a snapshot of the volume each day and keeps it for 5 days. The backups below keep a copy outside Fly.

| What | How | When | History |
|---|---|---|---|
| The database | Litestream, inside the Puma process group | Within seconds of each change | 30 days |
| The uploads | `UploadsBackupJob` | Every night, new files only | A copy is never deleted |
| A check of the database copy | `BackupVerificationJob` | Every night | A failure shows in `/dev/jobs` |

The queue database is not copied. The app makes a new one when it starts.

## Turn on the backups

1. Make a private bucket at an S3-compatible provider (AWS S3, Cloudflare R2). Use a bucket that has only the backups.
2. Make an access key that can list, read, write, and delete objects in this bucket only. Litestream deletes history that is older than 30 days.
3. Open the production credentials: `bin/rails credentials:edit --environment production`. Add the keys in the editor:

   ```yaml
   backup:
     bucket: sfruby-backups
     access_key_id: ...
     secret_access_key: ...
     region: us-west-2
     endpoint: https://<account id>.r2.cloudflarestorage.com
   ```

   AWS S3 needs `region` and no `endpoint`. Cloudflare R2 needs `endpoint` and no `region`.
4. Commit `config/credentials/production.yml.enc` and deploy.
5. Copy the uploads now, and check the database copy:

   ```sh
   fly ssh console -a sfruby-rails --user rails
   cd /rails
   bin/rails backups:save_uploads
   bin/rails runner 'puts Litestream.verify!(BackupVerificationJob::DATABASE_PATH)'
   ```

   The last command prints `true` when a fresh restore has the newest data.

## Restore the database

Changes that visitors make between steps 2 and 4 are lost. Work as the `rails` user, or the app cannot write to the restored file.

1. Open a shell: `fly ssh console -a sfruby-rails --user rails`, then `cd /rails`.
2. Restore the copy next to the database. To go back to a moment, add `-timestamp=2026-12-22T18:00:00Z`.

   ```sh
   bin/rails litestream:restore -- --database=storage/production.sqlite3 -o=storage/restored.sqlite3
   sqlite3 storage/restored.sqlite3 "pragma integrity_check"
   ```

3. Put it in place, and keep the old files:

   ```sh
   mkdir storage/before_restore
   mv storage/production.sqlite3 storage/production.sqlite3-* storage/before_restore/
   rm -r storage/.production.sqlite3-litestream
   mv storage/restored.sqlite3 storage/production.sqlite3
   ```

4. Restart the app from your computer: `fly machine restart <machine id> -a sfruby-rails`.
5. Look at the site. Then delete `storage/before_restore`.

## Restore the uploads

Restore the database first, because it has the list of the files. Then, on the server:

```sh
bin/rails backups:restore_uploads
```

The command copies only the files that are missing.
