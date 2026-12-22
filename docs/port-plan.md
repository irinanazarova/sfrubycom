# Porting sfruby.com from Astro to Rails

The Astro site stays in production until every route has a Rails twin that matches it in screenshots at 390x844 and
1440x900. The Rails app is the private repository `irinanazarova/sfrubycom-rails`. It imports its first data from a
checkout of the Astro site next to it (`../sfrubycom/src/data`, or `ASTRO_ROOT`).

## Done

- The redprints base without the advent domain: auth for organizers only, Avo at `/admin`, Solid Queue, Kamal.
- The 8-bit design system in cascade layers, every token documented (`config/design_system.yml`).
- The page shell: header, skyline footer, mobile tab bar with the More sheet, `Shared.PageHero`.
- `Conference` with `ticket_url(placement)`, the UTM contract of `ticketLink`.
- `/startups`: the page with a details dialog for each startup, the request spec with the N+1 check, a system spec and the card previews. It lists `Company.listed_startups`: a company whose product runs on Ruby (`ruby_product`), once someone from it spoke at a meetup or the conference, or a talk was its demo. Big product companies such as GitHub and Gusto qualify the same way. Still on the Astro side: the presenter in the dialog. The "Hiring" badge and the open roles come from the live jobs of the company. The demo video is the video of the demo talk (`Company#demo_video`).
- `Company` with one `logo`, `Company::Alias` for the other spellings and `Company.identify(name)`; `funding_stage` is a nullable enum.
- Hosts: a host is a company that hosted a meetup or a workshop (`Company.hosts`; a party does not count), and every host has a `HostProfile` with its `OpenSourceProject` rows, imported from `hosts.js`.
- `Event`, synced hourly from the Luma calendar by `luma_id` (`LumaSyncJob`, `bin/rails luma:sync`). The sync writes the columns Luma owns and fills kind, host and conference only while they are blank.
- `Person`, `Talk` and `Talk::Speaker`, imported from the 2025 program, the meetup recordings and the 2026 schedule (`bin/rails astro:import:talks`). The affiliation, bio, role and sprite are per talk, on `Talk::Speaker`, so next year's sprite style does not overwrite this year's. The 2025 conference is a row like 2026.
- `/meetup`: the next meetup and the other upcoming events from `Event`, the two newest meetup recordings, the hosts grid with a details dialog for each host, the request spec with the N+1 check, a system spec and the previews. The "Hiring" badges and open roles of a host come from its live jobs.
- `Video` and `Video::Chapter` for the meetup recordings: a recording belongs to its event, and each talk is a chapter at its start second. The other videos come with `/videos`.
- `/jobs`: the job board with its filters, search, the posting rules and the "Post a Job" sheet, read from `Job` (imported from `jobs.js`) through `Job::Board`; the jobs of job board sponsors first. `SponsorTier` and `Sponsorship` for 2026 and 2027, with `job_board` on the tier. Approval in Avo posts to Slack; `/jobs/post` redirects to `/jobs`; `JobBoardScanJob` proposes new postings for review and marks the live jobs whose posting closed (`docs/jobs-platform.md`). Turn off the Astro scan and Slack workflows at cutover.
- `/videos`: the playlist with its categories, the player and the summaries. `Video` gains the conference talks, the startup demos, the 2026 talks and the interviews (`Astro::VideosImport`); `Company#demo_video` replaces `demo_youtube_id`. Still missing: the July 2024 recording, which has no Luma event.
- `/news` and `/news/rss.xml`: the feed with its category filter and search, the same 195 items and the same RSS items as the Astro site. `NewsItem` and `NewsItem::Reaction` have Avo resources and `bin/sfruby` resources; until cutover the import overwrites them from `news.json`.
- `/sponsor-2026`: the packages, the reasons to sponsor, the sponsor wall and the email sheet. `SponsorPackage` holds the price, the payment link and the benefits; `SponsorTier` gains the wall's logo size, heading color and shared rows; `Company#logo_shape` marks the wide and tall logos; the organizers are a tier with `organizers`. The 2025 sponsors are rows. Tiers, sponsorships and packages are editable in Avo and through `bin/sfruby`. Still on the Astro side: the companies attending, which move with the home page.
- `/sponsor-2027` (the current sales page; `/sponsors` redirects there) and `/sponsors-2025`: the 2027 packages with an inquiry email for each, the 2026 wall, the 2025 packages with their slots and the confirmed sponsors. The 2027 comparison rows are not on any page, so they are not imported. Still on the Astro side: the companies attending (home page) and the `/sponsor-2027.md` twin (with the llms files).
- `/` (the home page): the conference hero with the current ticket tier (`TicketTier`, imported from `conference-2026.js` and `conference-2027.js`, with an Avo resource and a `bin/sfruby` resource) and the dragon, the sponsor ticker from the latest sponsored conference (`Company#logo_on_dark` for the brands that bring their own dark logo), the 2026 recap with the stage loop and the talk videos by day (`Video#duration_seconds`), the venue still, the next meetup and the community band. The band links Jobs and Slack; News left it with `/news`. Still on the Astro side: the Konami easter egg, the copy-link buttons beside the section headings, and the `.md` twin.
- The small pages of the header, the tab bar and the footer: `/about`, `/contact`, `/host`, `/scholarship`, `/cc` and `/photos`. `PhotoAlbum` holds the albums of `events.js`, editable in Avo and through `bin/sfruby`. Still on the Astro side: the island links band (`shared/_island_nav`) of /startups, /videos and /news.
- `/2026`, `/schedule-2025` and `/speakers-2025`: the schedule by day with the day tabs, a sheet for each talk that `?speaker=` (2026) or `#<talk>` (2025) opens, the 2026 sponsor wall and the crew. `Conference::Day`, `ScheduleBlock`, `ScheduleBlock::Slot`, `ConversationGroup` and `Conference::CrewMember`, imported from `schedule-2026.js`, `schedule.js` and `crew-2026.json`, with Avo resources and `bin/sfruby` resources (the JSON columns, the day links and the group hosts, only in Avo). The CFP titles, abstracts, roles and links of 2026 come from `cfp-talks.json`. Still on the Astro side: the companies in the room (with `/sponsor-2027`), the 2025 venue map and the lunch guide (`/lunch`).
- URLs and search engines: the `netlify.toml` redirects in `config/routes/redirects.rb`, one URL per page (www and trailing slashes redirect), the canonical link, `robots.txt` with `Content-Signal`, a sitemap from `config/site_pages.yml`, the branded 404 page, and `noindex` off the canonical host. The fonts, favicons, OG images, sprites and PDFs that the pages load are in `public/`, and the app no longer serves the Astro `public/` folder.
- Markdown twins (`.md.erb` next to the HTML template) for `/`, `/meetup`, `/jobs`, `/startups`, `/videos`, `/sponsor-2026` and `/sponsor-2027`, `Accept: text/markdown` negotiation, the `Link` headers, `/llms.txt` and `/llms-full.txt` from `config/site_pages.yml`. The twins of `/2026`, `/about`, `/scholarship`, `/lunch` and `/manager` come with their pages.
- No comments in code: names, specs and docs carry the knowledge (the `self-documenting-code` skill), enforced by RuboCop, herb-lint and `script/no-comments.mjs`.

## Data model

One record per real thing. Today the same company sits in up to six files under different ids and spellings, and
the joins between them are by name.

| Model | From | Notes |
|---|---|---|
| `Company` | 2025 `sponsors`, `hosts`, `startups`, `COMPANY_META`, job `companyId`/`companyName`, `job-watchlist` | Done: one `logo`, aliases, startup funding as columns, host prose on `HostProfile`. |
| `Conference` | `conference-2026.js`, `conference-2027.js`, events.js conferences | Done, with the ticket tiers as `TicketTier` (no sales counter). |
| `SponsorTier`, `Sponsorship` | `sponsorTiers*`, `conference2026SponsorTiers`, `sponsors2027` | Done for 2026: the tiers with `job_board` and the wall's display, the sponsors in order, the 2025 roster, and `SponsorPackage` for what 2026 and 2027 sell. The 2025 packages carry `slots`, `slots_claimed` and `on_sale`. Company x tier, unique on the pair, so a company can hold two tiers in one year (Ruby and Travel). Display size and order on the tier. The 2025 archive becomes rows. `isJobBoardSponsor` and `isBoostedSponsor` become scopes on ids instead of name prefixes. |
| `Person`, `Talk`, `Talk::Speaker` | `speakers.js`, `talks.js`, `conferenceSpeakers`, schedule-2026 sessions, meetup recordings | Done, without the CFP sync: `cfp_id`, `cfp_title` and `cfp_abstract` are there for it. The speaker details of a talk (role, bio, sprite) are edited in the CFP app, a separate Rails app; this site reads them through the CFP sync and has no form for them. `display_title` is the CFP title once it is real and the placeholder until then. No `status` column. The crew is `Conference::CrewMember`. |
| `ScheduleBlock`, `ConversationGroup` | `schedule.js`, `schedule-2026.js` | Done: times as Pacific timestamps, the talks as `ScheduleBlock::Slot` rows, the days as `Conference::Day`. |
| `Event` | the Luma calendar | Done. The three 2024 events in `events.js` that are not on the calendar are not imported. |
| `Video` | talk `youtubeId`, `meetup-recordings`, `em-videos`, `videos-2026`, `youtube-dates.json`, `talk-summaries.json` | Started: the meetup recordings, with each talk a `Video::Chapter` at its start second. Done with `/videos`: the conference talks (a video with one chapter), the interviews (no talk), `recorded_on` and `summary`. |
| `Job` | `jobs.js`, including the commented PENDING / ARCHIVED / OUT OF SCOPE blocks | Done: the live jobs, chips checked against `Job::CHIP_KINDS`, `status` (pending review, held, live, archived) with `hold_reason`, `archived_at`, `archive_reason` and `replaced_by`, the commented blocks as held and archived jobs, the review actions in Avo and the `/api` resource. The bots come next (`docs/jobs-platform.md`). |
| `NewsItem` | `news.json` | Done: optional company, reactions as `NewsItem::Reaction` rows. |
| `PhotoAlbum`, `Place` | `events.js` albums, `lunch-2026.js` | `PhotoAlbum` done: the photo URLs as a list, the conference or the event of each album. `Place` is still to do. |

Configuration that is not records goes to typed configs (`CommunityConfig`, a `ConferenceConfig` per year) or stays
as copy in the views: sponsor FAQs, "why sponsor" blocks, the venue guide, the scholarship FAQ.

Not migrated: `src/content/talks.json` (placeholder data, nothing imports it) and `src/data/homepage-news.js` (no
importer). Known bad records get fixed on import: the 2025 sponsor `intercom` named "Avo", speaker `adrian-marin`
with an empty id, `ryan-odonnell` with a duplicate `title`.

## The decision before jobs move

Jobs are the riskiest move. Three things read `src/data/jobs.js` as a file today:

1. `scan-job-boards.yml` regex-reads the raw file, comments included, to choose which boards to scan, and its review
   job opens a PR that edits `jobs.js`.
2. `jobs-to-slack.yml` finds new jobs by diffing ids between commits.
3. The private `ruby-jobs-archive` repo imports `scripts/lib/job-boards.mjs`.

With jobs in the database, the scan becomes a Solid Queue job that writes `Job` rows as `pending_review`, an
organizer approves them in Avo, and an `after_commit` on approval posts to Slack. Until then, a nightly import from
`jobs.js` keeps the Rails app in step and the bots keep working unchanged.

## Phases

1. **Read-only slices, imported from the Astro files.** `/startups` first (29 records, one model, no bots), then
   `/jobs` with its filters as Herb client state, then `/meetup`, `/videos`, `/news` with RSS. Each slice: model,
   import task, controller, views, Avo resource, request spec with N+1 checks, Lookbook previews, and a screenshot
   diff against the Astro page.
2. **Live data.** Luma sync and the CFP feed as recurring Solid Queue jobs; Avo becomes the place to edit.
3. **The bots.** The job board scan and Slack posting move to jobs reading the database.
4. **Twins.** Done for the pages that Rails has; each new page adds its own.
5. **Cutover.** Deploy to Fly.io (the preview `sfruby-rails` runs there now: one machine in San Jose, SQLite and the uploads on a volume), DNS switch, `APP_HOST=sfruby.com` in `fly.toml`. A page that still uses a file of the Astro `public/` folder copies it into `public/`.
   - [ ] **Before the DNS switch: set up backups.** The repository has none. Copy `storage/production.sqlite3` to
     S3-compatible storage with Litestream. Back up the uploads too, because Litestream copies only the database: move
     them to a bucket, or copy the volume on a schedule. Restore a backup once to make sure that it works. See
     [production.md](production.md), sections 2 and 3.
