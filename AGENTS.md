# Advent Development Guidelines

This is an **advent calendar** app: each day of December opens a question, and users reply, comment, and react. The app is a redprint (a template app): a custom version changes the theme, the config, and the customizable components.

Stack: Rails 8.2, Ruby 4, SQLite, Hotwire (Turbo + Stimulus), import maps + Propshaft, ERB with Herb and ReActionView, plain CSS, Avo 4 (admin), Kamal (deploy).

## Commands

Run the commands from the project root. For the Docker setup (dip, and how agents run in the container), see [.dockerdev/README.md](.dockerdev/README.md).

- **Set up**: `bin/setup`
- **Run the server**: `bin/rails s` (http://localhost:3000). In development, Solid Queue (jobs and recurring tasks) runs inside Puma in async mode (only if Puma runs in a single mode).
- **Run tests**: `bundle exec rspec`; one file or example: `bundle exec rspec spec/path/to/file_spec.rb:LINE_NUMBER`
- **Check previews and the design system**: `bin/rails lookbook:spec` (the specs in `lookbook/spec`: a smoke spec renders every Lookbook preview; a design system spec checks that `config/design_system.yml` describes every token of `tokens.css` and every class of `typography.css`)
- **Lint Ruby**: `bin/rubocop` (`-A` for autofix)
- **Lint templates**: `bin/bun herb-lint` (one file: `bin/bun herb-lint app/views/path/to/file.html.erb`)
- **Check for comments**: `bin/bun script/no-comments.mjs` (JavaScript, CSS, YAML, shell, Dockerfiles, HTML; RuboCop and herb-lint check Ruby and ERB)
- **Check architecture**: `bundle exec archspec check`
- **Edit site data**: `bin/sfruby login` once (the site URL and an API token), then `bin/sfruby schema`, `bin/sfruby show companies gusto`, `bin/sfruby update companies gusto industry=Fintech` (`bin/sfruby help`; see "Agent API and CLI")
- **Deploy the preview**: `bin/fly-deploy` (Fly.io app `sfruby-rails`, https://sfruby-rails.fly.dev). It copies the `public/` folder of the Astro checkout into `astro/` (not in git) for the image, since the Astro bots still write the images there, and passes the Ruby version of `.ruby-version`. The database and the uploads are on the `sfruby_storage` volume at `/rails/storage`; `fly ssh console -a sfruby-rails` opens a shell.

Lefthook runs RuboCop, herb-lint, and the comment check on `pre-commit`, and archspec, the Lookbook previews check, and Brakeman on `pre-push`. A check runs only when the files of its `glob` change. CI runs all of them. In Claude Code, a `Stop` hook (`.claude/hooks/lefthook.sh`) runs all these checks on the changed and the new files (the `validate` hook in `lefthook.yml`) when you finish; fix the problems that it reports. Do not skip the hooks with `--no-verify`.

## Dev URLs

- App: http://localhost:3000. Sign in with "Developer Login" and any email (the seeds have `admin@example.com`, an admin).
- Avo admin: `/admin` (admins only)
- Email inbox (letter_opener_web): `/dev/letters`
- Jobs (Mission Control, admins only): `/dev/jobs`
- Lookbook (UI previews): `/dev/lookbook`

## Architecture principles

The app follows layered architecture (see *Layered Design for Ruby on Rails Applications* and the `layered-rails` skill). Data flows top-down: **Presentation → Application → Domain → Infrastructure**. Lower layers never depend on higher ones. `Archspec.rb` defines the layers, and `archspec check` enforces them:

| Layer | Folders |
|---|---|
| Presentation | `app/controllers`, `app/helpers`, `app/avo` |
| Application | `app/agents`, `app/forms`, `app/jobs`, `app/mailers`, `app/notifiers` |
| Domain | `app/models`, `config/configs` |
| Infrastructure | `app/lib` |

**Where to put new code:**

| Kind of work | Goes in | Example |
|---|---|---|
| Business logic on one model | A method on the model | `Question.december` |
| Shared model behavior | A model concern, named `-able` | `Localizable` |
| Shared controller behavior | A controller concern, named `-ed` | `Personalized` |
| A value object stored in a JSON column | A StoreModel class under the model namespace | `User::UISettings` |
| Code that is not a model (data lookups, wrappers) | `app/lib/`, with a general name | `CLDRLite` |
| Static reference data | A YAML file in `config/` | `config/cldr.yml` |
| Typed config | An `ApplicationConfig` subclass in `config/configs/` | `AppConfig` |
| A write that is more than one model update (sign-in, registration) | An `ApplicationForm` subclass in `app/forms/` | `Auth::OAuthForm` |
| Admin panel code (resources, actions, custom fields and their components) | `app/avo/`; an action is a class nested in its resource | `Avo::Resources::User::InviteAction`, `app/avo/fields/translations_field/` |

**Anti-patterns to avoid:**

- Models do not read `Current` and do not get the `request` or `params`. The controller extracts plain values from the request and passes them as explicit arguments (`User::UISettings.from_locale(locale)`, `question.localized_title(current_ui.content_locale)`).
- Do not put business logic in controllers. Controllers are HTTP glue.
- Do not invent methods on existing classes when Rails has a convention for it (attribute defaults, `normalizes`, model validations, `find_or_create_by`). Inline a private method that only one caller uses.
- A form object does one operation and follows the form object pattern of the `layered-rails` skill (`.claude/skills/layered-rails/references/patterns/form-objects.md`), as `Replies::CreateForm` does. It does not answer questions for controllers (no `registered?`) and does not switch between operations (no `connecting?`). A different operation gets its own form or its own controller action, or a plain model call when one model update is enough (connect an OAuth account: `current_user.oauth_providers.find_or_create_by`).
- Models keep data, not presentation. Store raw values (for example, a day number, not a day name).
- Fix an archspec violation in the code. Do not suppress it.

## High-level architecture

**Questions and replies.** Each day of December (24 or 31 days, set in the config) has a question: a title, a rich text body, and a cover. An admin writes questions in the admin panel; a recurring job opens the questions of the day at midnight in the app time zone (`Question::PublishJob`). Users see only open questions; admins see all and can open one at once. A user writes one reply for each question, as rich text with images (Lexxy), and can edit or delete it. Images that nothing uses anymore are purged by a daily job.

**Localization.** There are two kinds of locales:

- **Content locales** (`AppConfig.content_locales`): the languages that questions, replies, and comments can be translated into. A record keeps its original text and its translations (`Localizable`: `localized_<field>(locale)`, `localized_rich_<field>(locale)` for rich text). Always pass the locale explicitly. The original language (`original_locale`) is empty until it is known: the translator detects it, an admin sets it for a question. The "Translate" button runs `TranslationJob`, and the job sends the result to the user's stream (`[record, user]`).
- **UI locales**: Rails I18n, `config.i18n.available_locales` in `config/application.rb`, a file in `config/locales` for each one (`rails-i18n` has the Rails strings). Add a key to every locale file.

**User settings.** A user has a UI locale, a content locale (empty: the UI locale), a first day of the week, a time zone (empty: automatic), and the choice to show translations automatically. Views read them through `current_ui`: the settings of the current user, or, for guests, the settings from the `Accept-Language` header. A new user gets the settings from the request.

**Time zones.** Each request runs in the user's time zone (`Personalized`): the zone from the profile, else the browser zone (`app/javascript/time_zone.js` writes it to the `time_zone` cookie), else the app zone (`AppConfig.time_zone`). Times that belong to the advent (a question opens at midnight in the app zone) use `AppConfig.time_zone` explicitly. Jobs, broadcasts, and mailers run outside a request, in the app zone. A broadcast to a shared stream (`[question, :live]`, `[reply, :comments]`) renders no absolute times: it sends a refresh (`refresh_frame`), so each client fetches the times in its own zone, or it renders zone-free times (`time_ago_in_words`). A per-user broadcast or an email that renders an absolute time sets the zone of its recipient (`Time.use_zone`).

**Authentication.** Every page requires a login (the `Authenticated` concern). Users sign in with OAuth (GitHub, Google; each one is optional), magic links, or invitations from an admin; outside production, with the developer login. The config sets who can create an account via OAuth. A user can connect more OAuth accounts on the profile page.

**Configuration.** Typed config classes (`anyway_config`) are in `config/configs/`. `AppConfig` (`config/app.yml`) has the app settings: the app name, the time zone, the host, the advent year and days, the content locales, and the OAuth registration. Read config classes, not `ENV[...]`. An environment variable overrides a setting (`APP_HOST=sfruby.com`). A setting with a unit has the unit in its name (`magic_link_ttl_minutes`, `invitation_ttl_days`). `CommunityConfig` (`config/community.yml`) has the links of the community outside the site: Slack, Luma, Substack, the talk form, and the social accounts. The Slack invite link expires from time to time: put the new one there.

**Startups.** `/startups` lists `Company.listed_startups`: a product company whose product runs on Ruby (`ruby_product: true`), once someone from it spoke at a meetup or the conference, a talk was its demo, or it gave a Startups on Rails interview (`startups_on_rails_interview`; the import marks the ones `startups.js` lists without a talk). The ones with a demo video come first: the video of a demo talk of the company (`Company#demo_video`). A company that an import created from a speaker's affiliation is not a Ruby product until an organizer marks it in Avo. A card opens the startup's details in a native `<dialog>` (a bottom sheet on phones), with no JavaScript of its own: the invoker commands (`commandfor`, `command`) and `closedby` are HTML. `app/javascript/invoker_commands.js` stands in for them in browsers that lack them (Safari before 26.2), and `behaviors/sheet.js` stops a playing video and returns focus to the card when a sheet closes. The page under an open dialog does not scroll (`html:has(dialog:modal)`). A valuation is a number of dollars (`valuation_usd`; `unicorn?` from $1B), and funding is a phrase as the source puts it ("$4.4M seed", "Bootstrapped"). The logo is the company's `logo` attachment, shown through its `:card` variant; a logo must be a format Active Storage can resize, so `AstroData#public_image` turns an SVG into a PNG first.

**Astro data.** Until each part of the site moves, its records come from a checkout of the Astro site next to this repository (`../sfrubycom`, or the folder in `ASTRO_ROOT`; `AstroConfig`), which also serves the images the records point at: `AstroData` runs `script/astro-export.mjs` with bun to read an export of a data file as JSON (an export that is a function is called with no arguments), and an import class under `app/models/astro/` writes the records (`Astro::StartupsImport`, run by `bin/rails astro:import:startups` and by `db:seed`). An import updates the records it finds by slug, so it can run again. The imports and `AstroConfig` go at cutover.

**Companies.** One record per company, whatever roles it plays (startup, sponsor, host, employer). Other sources spell a company in many ways, so every import finds it through `Company.identify(name)`: an alias first (`Company::Alias`, the name without a legal suffix or a parenthetical, lowercased), then the slug. A spelling that finds the wrong company or none is fixed with an alias in Avo. `funding_stage` is one of `Company::FUNDING_STAGES` or blank.

**Hosts.** A host is a company that hosted an SF Ruby meetup or workshop (`Company.hosts`, from `Event.hosted`); a company that hosted a party is not a host, and every host has a `HostProfile`: the long prose of the /meetup hosts grid, with its `OpenSourceProject` rows. `Astro::HostsImport` writes them from `hosts.js`; it fills a company's url, founding year, description and logo only where they are blank, so a fact another source wrote stays. It marks a host a Ruby product only for the tags "Built with Rails" and "Built with Ruby", and never Y Combinator, which is not a product company. Evil Martians organize SF Ruby and host no meetups, so they get no profile (`ORGANIZERS`). Every Avo resource needs its controller in `app/controllers/avo/`. Edit the Astro file, not the record, until the part moves; then Avo becomes the place to edit.

**Events.** `Event::LumaSync` reads the SF Ruby calendar through `Luma::Client` (`LumaConfig`: `LUMA_API_KEY`, `LUMA_CALENDAR_ID`) and upserts each event by `luma_id`, every hour in production (`LumaSyncJob`) and on `bin/rails luma:sync`. It skips the conferences' own Luma pages. It writes the columns Luma owns (name, times, time zone, venue, address, URL) on every run, and fills kind, host and conference only while they are blank: the host is the company named after the last "@", "at", "by" or "with" in the event name, or the venue. An organizer's choice in Avo stays. A date is the event's local date (`local_date`), since a 7 pm Pacific meetup starts on the next UTC day.

**Talks.** A talk belongs to a conference or an event and has its speakers as `Talk::Speaker` rows, ordered by `position`. The speaker's company, role, bio and sprite are on that row, so they are as of that talk; a person is one record across years. `display_title` is the CFP title once the speaker published a real one, and `title` (the organizers' placeholder) until then. `Astro::TalksImport` writes the 2025 program, the meetup recordings (each tied to the event on its date, or the nearest event of its host) and the 2026 schedule, and reports the recordings it could not place. `bin/rails astro:import` runs everything in order: startups, hosts, the Luma sync (the hosts must exist before the sync can name them), talks, sponsors, then jobs (the sponsors must exist before the board can pin their jobs) and the boards of the job watchlist.

**Videos.** A `Video` is one YouTube video (`youtube_id`). A meetup recording belongs to its event (`Video.meetup_recordings`: every video with an event, a special meetup that Luma files as `community` included), and each talk in it is a `Video::Chapter`: the talk, its place in the recording (`position`) and the second where it starts (`start_second`). A talk is in one video at most. `Astro::TalksImport` writes the videos and chapters with the meetup talks, from `meetup-recordings.js`, and deletes the chapters of talks that left a recording. In that file a later talk with `timestamp: 0` has no known start: its chapter gets no `start_second` and links to the start of the video. A conference talk or a startup demo is a video of its conference with one chapter, and an interview is a video with no talk: its guest is the presenter (`presenter_name`, `presenter_role`, `presenter_company`). `Astro::VideosImport` writes them from `talks.js` (2025), `videos-2026.js` (by the speaker key of the 2026 schedule) and `em-videos.js`, with the summaries of `talk-summaries.json`, and deletes the videos with no event that left these files. `recorded_on` is the day of the meetup or the conference day; an interview has only its YouTube publish date (`youtube-dates.json`). `position` orders the videos of one day as they ran on stage.

**Videos page.** `/videos` is one playlist, newest first: `Video::Playlist` makes a row of each talk of a meetup recording, then one for the full recording, a row of each conference talk, and a row of each video with no talk. A row's category comes from its talk: a meetup slot shorter than 12 minutes before the next talk, or one whose title is an announcement or a hiring call, or one the source marks `openMic`, is Open Mic (`Video::Chapter#open_mic_slot?`); a conference talk takes its kind. The query params choose the video (`?v=` and `?t=`, the links the Astro page shares) and the category (`?category=`). A row and a category are links that reload the page with a morph, as the job board does, so the list keeps its scroll; the player plays at once only after a choice. The July 2024 recording has no Luma event, so it is not on the page until it gets one.

**Meetup page.** `/meetup` shows the next meetup (the first meetup of `Event.not_over`), the other events that are not over and the conference (`Conference.soonest`), the two newest meetup recordings, and the hosts that have a profile (`Company.most_hosting_first`: the company that hosted the most meetups and workshops first; a host that only the Luma sync knows has no profile yet). A host card opens the host's details in a sheet dialog, as a startup card does; `shared/_sheet` is the dialog for both. The Luma sync writes the cover, `registration_open` and `spots_remaining` of each event every hour, so "12 spots left" can be an hour old. The page shows the spots only while registration is open; the sync stores a cover that is not https as none and a negative count as 0, so one odd value does not stop the sync. A host with live jobs (`Company#live_jobs`, `#hiring?`) shows a "Hiring" badge and its count of open roles on its card, and its dialog lists the roles (`jobs/_open_roles`), each a link to its card on `/jobs`. A startup card and its dialog show the same.

**Jobs.** `/jobs` is the job board. A `Job` belongs to its company and keeps the posting as the source wrote it: the location, the salary and the title are text, and the filters read them (`Job#work_types`, `#geos`, `#level`, `#salary_ceiling_usd`). A job is entry level by its title ("New Grad", "Early Career", "Intern") unless the record sets `entry_level`. Its chips come from a fixed vocabulary of three kinds (`Job::CHIP_KINDS`: focus, stack, signal), and Ruby itself is never a chip. The industry and the stage filters read the company (`industry`, `growth_stage`). `Job::Board` filters the jobs by the query params (`?worktype=remote,hybrid&level=entry&salary=150&q=hotwire`: the values of one filter widen the results, different filters narrow them) and counts each option as the results it would give, so the page offers only filters that lead somewhere. It puts the jobs of the job board sponsors first (`Company.job_board_sponsors`: a sponsor in a `SponsorTier` with `job_board`), then the entry-level roles, then the `featured` ones, then the newest. A filter link and the search reload the page with a morph (`turbo_refreshes_with`, `data-turbo-action="replace"`), so the scroll stays and an open filter sheet stays open: `shared/_sheet` keeps its `open` attribute through a morph, and `behaviors/sheet.js` does not close it before a refresh of the same page. The Slack post links `/jobs?level=entry`. `/jobs/post` redirects to `/jobs`, where the "Post a Job" sheet and the posting rules are: the Astro page had a placeholder form and a price that the posting rules do not have. `Astro::SponsorsImport` writes the tiers and sponsors of 2025 (none on the job board), 2026 (every tier but the organizers, Community, Travel and Media is on the job board) and 2027 (a tier whose benefits name job board postings), and `Astro::JobsImport` writes the jobs of `jobs.js`, fills a blank industry and stage of their companies from `COMPANY_META` (an organizer's choice in Avo stays), and deletes the jobs that left the file.

**Job lifecycle.** A job has a `status`: `pending_review` (a proposed role that an organizer has not read yet; the default for a new record), `held` (a real Ruby role that waits until its company sponsors or hosts, with `hold_reason`), `live` (on `/jobs`), or `archived` (off the board, with `archived_at`, `archive_reason`, and `replaced_by`, the live job that took its place). `/jobs` shows only live jobs. A live job needs every detail its card shows (company, title, location, type, description, date); a job under review or held needs a company and a title; an archived job needs only its slug and posting URL, because the old audits kept no more. A held job needs its `hold_reason` and an archived job its `archive_reason`. Each status change clears the details of the other statuses (`Job#approve`, `#hold`, `#archive`; the bang versions raise). An organizer changes the status in Avo with the actions of the job resource: Approve (dated today unless the job has a date), Hold for sponsorship, Archive; an action names each job it could not change and why. The API cannot change the status: an agent proposes a job (`bin/sfruby create jobs ...` makes it `pending_review`) and edits it, and a person approves it. An agent can also edit a live job, so a fix to a typo shows at once. The import deletes the jobs that left the file, except the ones that wait for review. When Approve puts jobs on the board, `NewJobsNotifier.deliver_later` enqueues `NewJobsSlackJob`, which posts one message to #jobs in the SF Ruby Slack through an incoming webhook (`Slack::Webhook`; `Slack::Mrkdwn` escapes the text and builds the links). `NewJobsNotifier` is a plain class (the app has no Noticed); it posts one message for a batch of jobs: each job links its card (`/jobs#<slug>`), the entry-level jobs come first with an "Entry level" tag and a link to `/jobs?level=entry`, a salary shows only when it has a figure (`Job#disclosed_salary?`), and past `NewJobsNotifier::MAX_LISTED_JOBS` the message points at the board for the rest (the format of `post-new-jobs.mjs` in the Astro repository). The webhook is `slack.jobs_webhook_url` in the credentials (`SlackConfig`); without it nothing is enqueued or posted. The import posts nothing, and an edit through the API posts nothing. `Astro::JobComments` reads the commented blocks of `jobs.js`: PENDING SPONSORSHIP becomes held jobs (the company line gives the name and the hold reason; a company that the site does not know is created), OUT OF ICP SCOPE and ARCHIVED become archived jobs (the audit heading gives `archived_at`, the paragraph or the note after the slug gives the reason). A commented role whose slug or URL a live job has is skipped. The section readers are `Astro::JobComments::ListingSection` and `ArchiveSection`. A generated slug is `<title>-<company>`.

**Job board scan.** `JobBoardScanJob` runs every morning (`config/recurring.yml`) while `JobBoardConfig.scan` is true (`job_board.scan` in the credentials; off by default, so development never scans) and calls `Job::BoardScan`. The scan adds the board of every job URL (`JobBoard.track_job_urls`; `JobBoard.locate` reads a Greenhouse, Ashby or Lever URL, or a careers page in `JobBoard::CAREERS_PAGES`), then reads each `JobBoard` through its reader in `app/lib/job_boards/` (public APIs, no key; a board that does not answer, or whose postings cannot be saved, gets `failed_at`, and the scan goes on to the next board). It writes each posting that `Job::PostingFit` accepts and that no job knows (`board_posting_id`, or the posting id in a job's URL) as a `pending_review` job, and sets `gone_from_board_at` on a live job whose posting left an answering board (a job that links only to the board root is not marked). To skip a proposed role, archive it with the reason; a deleted job is proposed again by the next scan. A job URL on a careers page of a new company domain needs an entry in `JobBoard::CAREERS_PAGES`. In Avo, the "Gone from its board" filter lists the marked jobs, and Approve, Hold and Archive clear the mark. `Astro::JobWatchlistImport` writes the boards of `job-watchlist.js` with their `evidence`. `docs/jobs-platform.md` describes the whole pipeline and the cutover.

**News.** Only admins can open `/news` and `/news/rss.xml` (`NewsController < AdminController`): a guest goes to the sign-in page, and another user gets a 404. The header and the tab bar do not link it, and a blog takes its place later. `/news` is the feed of Ruby startup and community news, newest first (`NewsItem`: a date, a headline, a summary, the link, a category of `NewsItem::CATEGORIES`, the source, and the company it is about when the site has it), with the readers' reactions as `NewsItem::Reaction` rows. A row shows the lead sentence of the summary (`NewsItem#lead_sentence`: the fewest first sentences that make 40 characters or more, counted from the first letter, read past abbreviations and decimals, as the Astro page cuts it), and `/news/rss.xml` has the whole summary with "(via source)". The RSS guid is `sfruby-news-<slug>`, so a slug stays once published. `NewsItem::Feed` filters by the query params as the job board does: `?category=funding,product` (the categories widen the results) and `?q=` (a search of the headline, the summary, the source and the company name); a category link and the search reload the page with a morph. Items of one day keep the order of the file: the import stores it in `position`; of two items with the same position, the newer comes first. Search finds a company name only when `Company.identify` finds the company (an alias in Avo fixes a miss). `Astro::NewsImport` writes them from `src/content/news.json`, overwrites the records, and deletes the ones that left the file: until `/news` moves, add and edit news in that file. After cutover, Avo and `bin/sfruby create news_items ...` are the places to edit.

**Sponsor pages.** `/sponsor-2027` sells the 2027 sponsorship (the header, the tab bar, the footer and `/sponsors` lead there), `/sponsor-2026` sold 2026, and `/sponsors-2025` keeps the 2025 packages with what each had left (`slots`, `slots_claimed`, `on_sale`; `sold_out?`) and the confirmed sponsors. Each page is an action of `SponsorPagesController` with its own template, since the copy of each year differs. `/sponsor-2026` showed the conference's `SponsorPackage` rows (a name, a price in dollars or none, a payment link or none, the benefits as a list of text), the reasons to sponsor (copy in the view), the sponsor wall, and the count of last year's sponsors (`Conference#sponsors_count`: each company once, the organizers not counted). Every "Contact" and "Get in touch" opens one email sheet with `CommunityConfig.sponsorship_email`. On `/sponsor-2027` each package has its own sheet (`sponsor_packages/_inquiry_sheet`): the mail link fills in a subject that names the package and its price, and a message that starts "Hi" and `CommunityConfig.sponsorship_contact_name` (change the two settings together). A package card without a price shows "Custom quote" (the 2025 table keeps the Astro "Special"); the import takes a price in dollars or "Special", and stops at any other. `/sponsor-2027` shows the 2026 wall under a disclosure, and the 2026 and 2027 pages count the 2025 sponsors (`sponsor_pages/_sold_out_2025`). `SponsorPackage#available?` (on sale with a slot left) shows a package as Available on `/sponsors-2025` and is the only state in which a page offers its payment link. The wall (`sponsor_tiers/_wall`) shows the conference's `SponsorTier` rows in order: the logo cards grow with `logo_size` (xl to xs), the heading takes the color of `heading_tone` (a role: accent, community, emerald, muted), and consecutive tiers with `shares_row` share one row, so two shared rows need a tier with a row of its own between them. The organizers are the first tier (`organizers`), off the job board. A company's `logo_shape` adjusts its logo on the wall, blank for most logos: `wide` (a mark and two words on one line) caps its width, `tall` (characters above a wordmark) draws it taller. A package is what a sponsor buys and a tier is where its logo shows, so the two lists are separate records: Until the home page moves (it shows the wall too), `Astro::SponsorsImport` overwrites the tiers, the sponsorships and the packages (the 2025 packages are `sponsorTiers` in `sponsors.js`: an emoji in a name goes to `emoji`, and a price that is not in dollars, "Special", is none) from `sponsors.js`, `sponsor-tiers-2026.js` and `sponsor-tiers-2027.js`, and deletes the packages that left them: edit those files, not Avo. A 2026 tier in `sponsors.js` needs a `size` and a `headingClass`, or the import stops, so a new tier never shows at a default size. The section of the companies attending moves with the home page, on `/sponsor-2027` too.

**Ticket links.** Every link to a Luma ticket page is `conference.ticket_url(placement)` with the class `ticket_event_class(placement)`. The URL puts the placement in `utm_source`, the only UTM that Luma keeps for each registration, and the year in `utm_campaign`. The class makes the `tagged-events` extension of Plausible send a "Ticket click" event with the placement as a property, so a ticket link needs no click script. A placement is a short kebab-case name for where the link is (`header`, `hero`). `Conference.upcoming` is the conference that the site sells.

**Emails.** Mailer templates are in `app/views/mailers/`, styled by `email.css` (values from the design tokens, inlined at delivery). Read `app/views/mailers/email.css.spec.md` before you change them.

**Admin.** The admin panel is Avo at `/admin`: companies and users (invite).

**Agent API and CLI.** Agents edit the site data with `bin/sfruby`, a command-line client of the JSON API at `/api` (plain Ruby, no Rails or bundler, so it runs from any checkout). `bin/sfruby schema` lists each resource with its key (a slug, a year or the id), its actions and its attributes: the type, whether it is writable, whether it is required, and the allowed values. `list`, `show`, `create` and `update` read and write records; `history` shows the changes made through the API. Every request carries an API token (`ApiToken`): an organizer issues one in Avo (API tokens, "Issue API token", shown once) or with `bin/rails 'api_tokens:issue[email,name]'`, and revokes it there. A token works while it is not revoked and its user is an organizer; the database keeps only its SHA-256 digest. Every write through the API is saved with `Revisable#save_with_revision`, which records the changeset and the token in a `Revision` (in Avo: Revisions), so an organizer can see who changed what and change it back by hand. The revision is part of the save, so `save_with_revision` is a model method and not a form; an API write that changes two records would be a form that calls it for each. A record's revisions stay after the record is deleted. A resource is an `Api::RecordsController` subclass that names its model, its key and its writable attributes (a JSON column takes a list: `chips='["Backend","Hotwire"]'`); an attribute that is not writable, such as an event's name that Luma owns, is refused with 422. The API cannot delete. To edit a model through the API, include `Revisable` in it, add its controller and its route. A record that an Astro import writes is overwritten by the next import until its part of the site moves.

## UI and CSS

Read [STYLE.md](STYLE.md) before you change a template or a stylesheet. Short version:

- Plain CSS in cascade layers. `theme.css` has the brand knobs, `tokens.css` derives the design tokens from them. Colors use OKLCH.
- A template keeps its styles in a `<style scoped>` block, in `@layer components`.
- Component CSS has no absolute values: use semantic tokens (`--icon-md`, `--avatar-sm`).
- Text: a role class (`.text-page-title`, `.text-meta`). Space: a role token (`--gap-inline`, `--padding-card`), never `--space-N` or `--text-*`. `docs/design-system.md` explains the roles; a new token or text class needs its purpose in `config/design_system.yml`.
- Every partial declares strict locals, also `<%# locals: () -%>` when it takes none.
- No `capture`: extract reusable markup into a partial (`shared/`). Do not make a helper for logic that only one template uses.
- Icons: the `svg` helper of `avo-icons` (Tabler set).

**Pages.** A page sets its title and description with `provide :title` and `provide :description`. A page whose top is light (no sky hero) adds `provide :light_top, true`: the header then starts solid with the dark name, and stays solid. Over a sky hero, the header starts transparent and turns solid after the page scrolls 50px (`behaviors/header.js`). An inner page opens with `<Shared.PageHero title="Jobs" />` (see STYLE.md, Component tags).

**Previews.** Lookbook previews live in `lookbook/previews/`, in the folder of the partial (`users/avatar_preview.rb` for `users/_avatar`). A preview class (`ApplicationViewComponentPreview`) has one method for each state, grouped with `# @!group`; each method calls `render_with(...)`, and the `<name>_preview/default.html.erb` template renders the partial with these locals. Build the records in memory with the helpers of `ApplicationViewComponentPreview` (`build_user`, `build_question`, `build_reply`); do not read the development database (an exception: the digest email preview reads it, because its mailer loads the records by id). Email previews inherit `ApplicationMailerPreview` (`render_email`). The core styles (buttons, form controls) have previews in `lookbook/previews/core/`, with one template for each scenario (`core/buttons_preview/variants.html.erb`). The tokens have the Design System section (`lookbook/previews/design_system_preview.rb`): it reads them with `DesignSystem` (`lookbook/lib/design_system.rb`), so a new token shows up there by itself. When you add a global class or a new token group, update these previews. When you add a partial or a new state of it, add or update its preview, and run `bin/rails lookbook:spec`. The "theme" display option in Lookbook switches light and dark, and the "viewport" option shows a preview in a phone-sized frame (mobile). To open a preview with these options from a script (screenshots), pass them as URL-escaped JSON in `_display`: `?_display=%7B%22theme%22%3A%22dark%22%7D` (`{"theme":"dark"}`; add `"viewport":"mobile"`). Lookbook keeps the choice in a cookie. A page (the calendar, the question page, the profile) has a partial with the page body and a whole-page preview with `layout "lookbook/page_preview"` (the app header around the page).

Custom herb-lint rules in `.herb/rules/` enforce STYLE.md. When you change the UI/CSS model (a new token group, a new pattern), update STYLE.md.

**Customizable components.** A customizable or optional component (`theme.css`, `shared/_logo`, `layouts/_decorations`; the icon files `public/icon.svg` and `public/icon.png`, made from the logo mark) keeps everything about it in one place (markup, styles, logic), so that a custom version of the app can replace it easily. Do not couple it to other templates.

## Code style

- [Standard Ruby](https://github.com/standardrb/standard) via RuboCop (`.rubocop.yml`, `.rubocop/`).
- Do not add `# frozen_string_literal: true`: Bootsnap freezes string literals in app code (`config/bootsnap.rb`), and `AllCops/StringLiteralsFrozenByDefault` in `.rubocop.yml` tells RuboCop. Change the two together.
- **No comments in code.** Ruby, ERB, JavaScript, CSS, YAML, shell, and Dockerfiles carry no comments and no commented-out code; tool directives stay (`rubocop:disable`, strict locals, `herb:disable`, Lookbook tags). Say it with a name, a method, a constant, a validation, or a spec. Put the reason for a decision in the commit message, and how parts work together in this file, STYLE.md, or `docs/`. The `self-documenting-code` skill (`.claude/skills/self-documenting-code`) has the recipes; three checks enforce the rule (see "Commands").
- Prefer explicit over implicit code. Follow the Rails conventions.

## Testing

The `advent-specs` skill (`.claude/skills/advent-specs`) has the details of these rules: which layer to test, each spec type with examples, the test tooling, data setup with test-prof, and how to debug flaky system specs.

### General rules

- Use `describe`, not `RSpec.describe`. Do not add type tags.
- Use FactoryBot factories (`spec/factories/`). Prefer `let_it_be` over `let!` when you create records. Use factory traits for attachments (`:with_cover`, `:with_avatar`).
- A spec other than a request spec has the class under test as the top-level `describe` argument and groups examples by method name (`describe ".december"`, `describe "#localized_title"`).
- Specs for a controller concern are controller specs of the class that includes it, with an anonymous controller that renders plain text or JSON (see `spec/controllers/application_controller_spec.rb`).
- Specs for a model concern use `with_model` (see `spec/models/concerns/localizable_spec.rb`).
- The `test` section of `config/app.yml` has its own values (it does not inherit `default`), so a customized app keeps the config that the specs assume. To test another config value, use `around { |ex| AppConfig.with(advent_days: 24, &ex) }`.
- Set the time with `travel_to`. A record that a spec compares with a traveled time gets an explicit timestamp before that time (`created_at: Time.zone.local(AppConfig.advent_year, 11, 30)`): `let_it_be` creates records at the real time, and the spec must pass on any day of the year.
- Create notifications with the `deliver` strategy: `deliver(:reaction, reactable:)` creates the record and delivers its notifier (`ReactionNotifier`; another one with `via: MentionNotifier`), and returns the Noticed event. A factory of a record with a notifier includes the `notifiable` trait (`spec/factories/notifiable.rb`).
- Make sure that a new test can fail: break the code once and run the test.

### Request specs

- Request specs use the path as the top-level `describe` argument (`describe "/questions"`), and one `describe` for each action (`describe "GET /"`). A request spec runs as a guest, because the site is public; tag a spec with `:signed_in` to sign in `user` (the shared context in `spec/support/contexts/request.rb`).
- `user` is a `let`. A record that needs it is a `let` too, not a `let_it_be`.
- Request specs check the behavior: the status, the redirect, the changes in the database. Check the content of a page in a system spec.
- `let(:request)` is always the request under test. The subject is the response: use `is_expected` and `expect { request }`.
- Put the query params in `let(:params)`. A context or an example changes them (`params[:filter] = "active"`, `specify "?filter=active"`).
- For a request with a payload, put the form fields in `let(:form_params)`, and wrap them in `let(:params) { {cable: form_params} }`. A context or an example changes `form_params`.

  ```ruby
  describe "POST /" do
    let(:form_params) { {name: "My Cable"} }
    let(:params) { {cable: form_params} }

    let(:request) { post "/cables", params: }

    specify do
      expect { request }.to change(user.cables, :count).by(1)
      is_expected.to have_http_status(:created)
    end

    specify "without name" do
      form_params[:name] = ""

      is_expected.to have_http_status(:unprocessable_content)
    end
  end
  ```

### N+1 tests

- `n_plus_one_control`: a request spec of a page with lists (the calendar `GET /`, the question page `GET /questions/:id`, the notifications `GET /notifications`) has an `N+1` context (`:n_plus_one`) with a `populate` block.
- When a page shows a new resource (an association, an attachment, a count), add it to the `populate` block, so that the test catches a new N+1 query. Give some users avatars (`:with_avatar`) to cover the attachment queries.
- Write the request in the expectation block (`expect { get root_path }.to perform_constant_number_of_queries`). The block runs once for each scale factor, so `let(:request)` (memoized) does not work there.

### System specs

- System specs (`require "system_helper"`, Cuprite) run only when you give their path: `bundle exec rspec spec/system`. Before them, a suite hook (`spec/support/system/precompile_assets.rb`) precompiles the assets into `public/assets-test`, so that compiling does not hit the timeouts (CI precompiles in its own step).
- Keep them as high-level as possible: start a flow from the user action (for example, call the Avo action, not the mailer). Use `sign_in_as(user)` to skip the sign-in steps. Drive the rich text editor with the Lexxy helpers (`with_editor`, `have_editor`, `have_no_editor` in `spec/support/system/editor_helpers.rb`).
- After an action that reloads or morphs the page, wait for the new page before the next action (for example, `expect(page).to have_no_editor`). The old page can still show the same button.
- Check client state (Herb) through its attributes (`aria-pressed`, `data-open-comments`) or through what the user sees.
- Headless Chrome has no hover capability: `@media (hover: hover)` does not apply. Check hover-only styles in a real browser.

### Don'ts

- Do not define helper methods (`def`) in spec files. Write the setup in the example or in `before_all`, or use `let`, `let_it_be`, and factory traits.
- Do not check HTML in request specs.
- Do not change the window size to make a test pass; change the test data (for example, more text to make a page scroll).
- Do not test Avo itself in the browser.
- Do not add pending examples.
- Do not add custom spec helpers for config.

## Reviewing a change

Do these steps before you report a feature or a fix as done.

1. **Run the specs.** The Stop hook does not run them:
   - `bundle exec rspec`;
   - `bundle exec rspec spec/system`, when you change a user flow or a page.

   When Brakeman reports a false positive, add it to `config/brakeman.ignore` with a note.
2. **Make sure that each new test can fail.** Break the code once, run the test, and restore the code.
3. **Do a layered review.** Run the `layered-rails` review (the `/layered-rails-review` skill, or the `layered-rails-reviewer` agent) on the changed files. In the request, give the design decisions that the user made, so that the review does not argue against them. Apply the fixes, or tell the user why you did not apply a fix. After large fixes, run the review again.
4. **Do a self-documenting review.** Run the `/self-documenting-review` command, or the `self-documenting-reviewer` agent, on the changed files: names, units, magic numbers, Rails conventions, and where the knowledge of each deleted comment went.
5. **Use the checklist of the area:**
   - live features (Turbo Streams, AnyCable): the checklist of the `anycable-rails` skill;
   - configuration: the `anyway-config` skill;
   - templates and styles: STYLE.md, and the Lookbook previews of the changed partials;
   - emails: `app/views/mailers/email.css.spec.md`;
   - pages with lists: the N+1 tests (see "Testing").
6. **Report.** Tell the user what you changed, what you checked, what you did not check, and the open questions.

## Docs style

- ASD-STE100 Simplified Technical English + NN/g readability.
- Keep temporary and personal documents in `*.local.md` files (git-ignored). Use another location only when the user tells you to.
