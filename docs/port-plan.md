# Porting sfruby.com from Astro to Rails

The Astro site stays in production until every route has a Rails twin that matches it in screenshots at 390x844 and
1440x900. The Rails app lives in `rails/` on the `rails-rebuild` branch, serves `../public` for images, and imports
its first data from `../src/data` and `../src/content`.

## Done

- The redprints base without the advent domain: auth for organizers only, Avo at `/admin`, Solid Queue, Kamal.
- The 8-bit design system in cascade layers, every token documented (`config/design_system.yml`).
- The page shell: header, skyline footer, mobile tab bar with the More sheet, `Shared.PageHero`.
- `Conference` with `ticket_url(placement)`, the UTM contract of `ticketLink`.
- `/startups`: `Company` with the startup columns and the `startup_logo` attachment, imported from `startups.js` and the demo talks of `talks.js` (`bin/rails astro:import:startups`), the page with a details dialog for each startup, the Avo resource, the request spec with the N+1 check, a system spec and the card previews. Still on the Astro side: the "Hiring" badge and the open roles (with `Job`), and the presenter in the dialog (with `Person`). The demo video is `demo_youtube_id` on the company until talks move to `Talk` and `Video`.
- No comments in code: names, specs and docs carry the knowledge (the `self-documenting-code` skill), enforced by RuboCop, herb-lint and `script/no-comments.mjs`.

## Data model

One record per real thing. Today the same company sits in up to six files under different ids and spellings, and
the joins between them are by name.

| Model | From | Notes |
|---|---|---|
| `Company` | 2025 `sponsors`, `hosts`, `startups`, `COMPANY_META`, job `companyId`/`companyName`, `job-watchlist` | `slug`, name, url, logo attachments per context (sponsor, host, startup, ticker), industry, stage. Host prose and startup funding as columns; open-source projects as child rows. |
| `Conference` | `conference-2026.js`, `conference-2027.js`, events.js conferences | Done. Ticket tiers as `TicketTier`. |
| `SponsorTier`, `Sponsorship` | `sponsorTiers*`, `conference2026SponsorTiers`, `sponsors2027` | Company x conference x tier. Display size and order on the tier. `isJobBoardSponsor` and `isBoostedSponsor` become scopes on ids instead of name prefixes. |
| `Person`, `Appearance` | `speakers.js`, `conferenceSpeakers`, CFP speakers, crew | Bio, track, keynote and sprite are per conference, on `Appearance`. `speaker_key` stays as a column so CFP matching keeps working. |
| `Talk` | `talks.js`, schedule-2026 sessions, CFP talks, meetup recording sub-talks | Speakers many-to-many. A demo links to its startup by id instead of `<id>-demo`. `cfp_id` for the CFP feed. |
| `ScheduleBlock`, `ConversationGroup` | `schedule.js`, `schedule-2026.js` | Times as Pacific timestamps, not "9:10" strings. |
| `Event` | `events.js`, `meetups.json`, Day 3 community events | `kind`, `luma_id`, `luma_url`, host company. Luma sync upserts by `luma_id`. |
| `Video` | talk `youtubeId`, `meetup-recordings`, `em-videos`, `videos-2026`, `youtube-dates.json`, `talk-summaries.json` | One table, optional `talk_id`, `published_on`, `summary`. Meetup sub-talks are chapters with a timestamp, so summaries stop depending on array order. |
| `Job` | `jobs.js`, including the commented PENDING / ARCHIVED / OUT OF SCOPE blocks | `status`, `archived_at`, `archive_reason`, `replaced_by`. Chips as a string array checked against the `CHIP_KIND` vocabulary. |
| `NewsItem` | `news.json` | Optional company; reactions as child rows. |
| `PhotoAlbum`, `Place` | `events.js` albums, `lunch-2026.js` | Small, last. |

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
4. **Twins.** `llms.txt`, `.md` routes as a Markdown format of the same controllers, `Accept: text/markdown`.
5. **Cutover.** Kamal deploy, DNS switch, redirects from `netlify.toml` into `config/routes.rb`. The images, fonts and sprites move from the repository's `public/` into `rails/public/`, and `config/initializers/astro_public_files.rb` goes.
