# Production checklist

The app runs as one process group: Puma serves the app, [Thruster](https://github.com/anycable/thruster) serves the assets and runs the AnyCable server, and Solid Queue runs the jobs. The repository has a production `Dockerfile`, a [Kamal](https://kamal-deploy.org) configuration (`config/deploy.yml`), and a `Procfile` for platforms that run one (see "Platforms with a Procfile" below).

Go through the list before the first deploy.

## 1. A server and a domain

- [ ] A server (or a platform) that runs Docker, with a persistent disk. One small server is enough for hundreds of users.
- [ ] A domain, and HTTPS. The app expects a proxy that terminates SSL (`config.assume_ssl` and `config.force_ssl` are on in `config/environments/production.rb`; the `/up` health check is not redirected). With Kamal, set your host in the `proxy:` section of `config/deploy.yml`.
- [ ] `host` in the `production:` section of `config/app.yml` (links in emails use it).
- [ ] `servers`, `registry`, and `image` in `config/deploy.yml`.

## 2. The database

The app uses SQLite: `storage/production.sqlite3` (the data) and `storage/production_queue.sqlite3` (the jobs).

- [ ] The `storage/` folder is on a persistent volume. The Kamal configuration mounts one: `redprints_advent_storage:/rails/storage`. Without it, a deploy deletes the data.
- [ ] Backups. Litestream copies the database to S3-compatible storage all the time, and a daily job copies the uploads. Both are off until the credentials have the storage keys. See [backups.md](backups.md).

**PostgreSQL instead.** A platform without a persistent disk needs a managed database. The switch to PostgreSQL needs no code changes: replace the `sqlite3` gem with `pg`, point `config/database.yml` to the database (`DATABASE_URL`), and run `bin/rails solid_queue:install` to make the schema of the job queue for PostgreSQL. Backups: use the point-in-time restore of the provider.

## 3. Uploads

Avatars, covers, and the images in answers are Active Storage files.

- [ ] **On the volume** (the default): the `local` service writes the files to `storage/`, on the same persistent volume as the database. `UploadsBackupJob` copies them to the backup bucket ([backups.md](backups.md)).
- [ ] **Or in a bucket** (AWS S3, Cloudflare R2, or another S3-compatible storage): set `AWS_BUCKET`, `AWS_ACCESS_KEY_ID`, `AWS_SECRET_ACCESS_KEY`, and, for a provider other than AWS, `AWS_ENDPOINT_URL` (or `aws.*` in the credentials; see `S3Config`). The app then uses the `s3` service of `config/storage.yml`. Use a bucket when you run more than one server, or when the platform has no persistent disk. Check it after the deploy: `bin/rails checks:s3` (it writes, reads, and deletes a test file).

The app serves the files and the image variants itself (`rails_storage_proxy` in `production.rb`) with permanent public cache headers, so a CDN in front of the app (and Thruster) can cache them. For more images or more traffic, see "imgproxy" below.

## 4. Secrets

Kamal reads the secrets from `.kamal/secrets`. The app needs two of them as env variables:

- [ ] `RAILS_MASTER_KEY`: the key of the production credentials. Create them with `bin/rails credentials:edit --environment production`: this writes `config/credentials/production.yml.enc` (commit it) and `config/credentials/production.key` (keep it out of git; `.kamal/secrets` reads it). Put the other secrets (below) into the credentials, or into env variables.
- [ ] `ANYCABLE_SECRET`: a long random string (`openssl rand -hex 32`). AnyCable and Rails use it to sign tokens and stream names.

## 5. AnyCable

The production server reads its settings from `anycable.production.toml` (the presets, JWT, no RPC, Turbo Streams, whispers): the Dockerfile and the `Procfile` set `ANYCABLE_CONFIG_PATH` to it. `anycable.toml` is for development, and the Docker image does not include it. Rails sends broadcasts to the server at `http://localhost:8080/_broadcast` (`config/anycable.yml`).

The settings that depend on the installation are env variables (`config/deploy.yml` sets them):

| Variable | Value |
|---|---|
| `ANYCABLE_SECRET` | The secret (see above) |
| `ANYCABLE_WEBSOCKET_URL` | `wss://<your host>/cable` |
| `ANYCABLE_ALLOWED_ORIGINS` | `<your host>` |

- [ ] Set the variables above in `config/deploy.yml` (or in the env of your platform).
- [ ] Check the connection between Rails and AnyCable after the deploy: `bin/rails checks:cable` sends a test broadcast and prints the response (`201 Created` means OK).
- [ ] One server: the broker keeps its data in memory, which is correct for one node. For several servers, AnyCable needs a shared broker (Redis, with AnyCable Pro) and a pub/sub adapter.

**Or: managed AnyCable.** [AnyCable+](https://plus.anycable.io) runs AnyCable Pro servers for you: your app connects to a hosted "cable" and sends broadcasts to it over HTTP. The app needs no WebSocket server in its container, and any number of app servers can use the same cable.

## 6. Email

The app sends magic links, invitations, notifications, and digests.

- [ ] An SMTP provider (Postmark, Resend, Amazon SES, Mailgun, or another one). Set `smtp.address`, `smtp.port`, `smtp.username`, `smtp.password` (credentials or `SMTP_*` env variables).
- [ ] The sender: `mailer.from` (and optionally `mailer.reply_to`). Use an address on a domain that you verified with the provider (SPF and DKIM records), or emails go to spam.
- [ ] Send a test email after the deploy: `kamal app exec 'bin/rails "checks:send_email[you@example.com]"'`.

## 7. Sign-in with OAuth (optional)

Without OAuth, people sign in with magic links and invitations. With it, they can sign in with GitHub or Google. Use `oauth_registration` in `config/app.yml` to choose who can create an account.

**GitHub:**

1. Open GitHub → Settings → Developer settings → OAuth Apps → New OAuth App (for an organization: the organization settings).
2. Homepage URL: `https://<your host>`. Authorization callback URL: `https://<your host>/auth/github/callback`.
3. Generate a client secret. Set `github.client_id` and `github.client_secret`.

**Google:**

1. Open the [Google Cloud console](https://console.cloud.google.com) and create a project (or select one).
2. APIs & Services → OAuth consent screen: set the app name and the support email. For people outside your Google Workspace, choose "External" and publish the app.
3. APIs & Services → Credentials → Create credentials → OAuth client ID → Web application. Authorized redirect URI: `https://<your host>/auth/google_oauth2/callback`.
4. Set `google.client_id` and `google.client_secret`.

## 8. LLM (optional)

- [ ] `llm.anthropic_api_key` for translations (the model: `llm.translation_model`).
- [ ] `llm.gemini_api_key` for cover images (the model: `llm.cover_model`).
- [ ] Check them after the deploy: `bin/rails "checks:llm:translate[Hello,es]"` and `bin/rails "checks:llm:cover[Hello]"`.

## 9. Jobs

Solid Queue runs inside Puma (`SOLID_QUEUE_IN_PUMA` in `config/deploy.yml`). The recurring tasks are in `config/recurring.yml`: open the questions of the day (at midnight in the app time zone), send the digests, and purge unused uploads. Admins can see the jobs at `/dev/jobs`.

## 10. The first admin

After the first deploy, create an admin in the console:

```sh
kamal console
```

```ruby
User.create!(name: "Your Name", email: "you@example.com", admin: true)
```

Then sign in with a magic link to this email (or with OAuth, if the account has the same email). Invite the other users from the admin panel (`/admin`).

## Platforms with a Procfile

Platforms that build the app from the repository and run a `Procfile` (Laravel Cloud, Heroku and similar) need no Dockerfile. The `Procfile` of the app:

```
web: HTTP_PORT=$PORT TARGET_PORT=3001 ANYCABLE_PORT=8080 ANYCABLE_CONFIG_PATH=anycable.production.toml bin/thrust bin/rails server
release: bin/rails db:prepare
worker: bin/jobs
```

- `web`: Thruster listens on the port of the platform (`$PORT`) and runs Puma (3001) and the AnyCable server. Set `ANYCABLE_PORT`: otherwise the AnyCable server also takes `$PORT`.
- `release`: the deploy command (the migrations; `db:prepare` loads the schema into an empty database). Some platforms read only the `web` line: set the deploy command and the background process in their settings.
- `worker`: the jobs as a separate process (do not set `SOLID_QUEUE_IN_PUMA`). Run one instance: the recurring tasks and the AnyCable server must not run twice.
- Most of these platforms have no persistent disk: use PostgreSQL (section 2) and a bucket (section 3).
- Set the env variables of sections 4 and 5, and the other secrets.

## Optional: imgproxy for images

By default, Rails resizes the images (with libvips) on the first request of each size. For more users or large images, use [imgproxy](https://imgproxy.net) with [imgproxy-rails](https://github.com/imgproxy/imgproxy-rails). The app has the setup ready; it is off until you turn it on:

- imgproxy resizes the images on the fly, outside the Rails process, and a CDN can cache the results.
- Rails only builds signed imgproxy URLs: no image processing in the app.

**In development.** Start imgproxy: `bin/imgproxy` (it installs imgproxy with Homebrew when it is missing), or `dip compose up -d imgproxy` in Docker. Restart the app: it finds imgproxy on start and uses it ("Using imgproxy for image transformation" in the log).

**In production:**

1. Run imgproxy next to the app (a Kamal accessory, or a hosted service). It fetches the original files from the app: allow your host with `IMGPROXY_ALLOWED_SOURCES`.
2. Set a key and a salt for signed URLs in imgproxy (`IMGPROXY_KEY`, `IMGPROXY_SALT`) and the same values in the app, with the public endpoint: `IMGPROXY_ENDPOINT`, `IMGPROXY_KEY`, `IMGPROXY_SALT` (or `imgproxy.*` in the credentials).
3. Check the URL: `bin/rails "checks:imgproxy[200,100]"` prints an imgproxy URL for the cover of the last question. Open it.
4. Turn it on: `ACTIVE_STORAGE_IMGPROXY=1`. The switch lets you set and check the endpoint before the app uses it.

Templates build image URLs with `polymorphic_url` (see `docs/herb.md`), so the images go to the imgproxy host.
