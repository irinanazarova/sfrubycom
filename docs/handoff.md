# Handoff: sfruby.com on Rails, December 4, 2026

This document is for whoever picks up the Rails port next. It covers where the work stands, the decisions behind it, the problems we know about and what comes next. The plan for the whole port is in [port-plan.md](port-plan.md), and the rules for the code are in [AGENTS.md](../AGENTS.md).

## Where the code is

- **The app is the private repo `irinanazarova/sfrubycom-rails`, on `main`,** checked out at `~/Projects/sfrubycom-rails`. It holds only the Rails app. Until December 4 the app lived in `rails/` of a branch of the public sfrubycom repo; the history was split out, so the 14 commits here are the Rails ones.
- **The app reads Astro data from a checkout next to it.** The imports read `../sfrubycom/src/data` and attach images from `../sfrubycom/public` (`AstroConfig`; set `ASTRO_ROOT` for another folder). A change merged to `main` in the public repo reaches the app after a `git pull` there and `bin/rails astro:import`.
- **CI runs on every push to `main` and every pull request:** Brakeman, the linters, the specs, the Lookbook specs and the system specs. It passed on December 4.
- **Nothing is deployed.** sfruby.com is still the Astro site on Netlify.

## What is done

| Commit | What it did |
|---|---|
| `399eefb` | `/startups`, the first page ported from Astro |
| `d7f14ba` | Fixes from a UI review of home, `/startups` and sign-in: pixel buttons, 44px touch targets, the sheet dialog's focus and video reset, a fallback for invoker commands in older Safari |
| `fd59203` | `Company` with one `logo`, `ruby_product`, a nullable `funding_stage` enum and `Company::Alias`; a time zone on `Conference` |
| `e4c17b3` | `HostProfile` and `OpenSourceProject`, imported from `hosts.js` |
| `05b0be7` | `Event` (hourly Luma sync), `Person`, `Talk`, `Talk::Speaker`; `/startups` derived from talks |
| `898328f` | Hosts are companies that hosted a meetup or a workshop; SVG logos turned into PNGs on import; import order fixed |
| `c7d6a14` | The README rewritten for this app; organizers get no host profile |

In the public repo, PR #198 added the Mux host profile to `hosts.js`, merged into `main`.

The repo also has the `this_is_ruby` gem in development, and the `.gitattributes` block it wrote marks `app/javascript/` as vendored, so GitHub reports the repository as Ruby. Run `bundle exec this_is_ruby` again when the frontend folders change.

With the Luma key set, a fresh `bin/setup` gives 44 events, 241 talks, 139 people, about 105 companies, 18 hosts with 18 profiles, and 33 companies on `/startups`.

## Decisions made with Irina

These came out of the data design review on December 4. The design is also in a private artifact: https://claude.ai/artifact/9tUzRGqi8rttzvDALb6xcq.

- **A host is a company that hosted a meetup or a workshop.** Parties do not count: CodeRabbit (the 2026 speakers evening) and GitButler (the 2025 afterparty) are not hosts. Rails Girls at Mux counts as a workshop. Every host has a `HostProfile`. Evil Martians organize SF Ruby and host no meetups, so they have no profile.
- **`/startups` lists any company built on Ruby once someone from it spoke** at a meetup or the conference, or a talk was its demo. Big product companies such as GitHub and Gusto qualify the same way. The query is `Company.listed_startups`.
- **A speaker's sprite belongs to each conference.** The sprite style is likely to change next year, so the sprite is on `Talk::Speaker` (with the company, role and bio as of that talk), and a `Person` is one record across years.
- **A company can hold two sponsor tiers in one year** (Ruby and Travel, for example). When sponsors move, `sponsorships` is unique on (sponsor tier, company).
- **The 2025 archive becomes database rows.** The 2025 conference is already a `Conference` row, and its program is imported as talks.
- **Defaults taken without a separate decision:** `funding_stage` is a nullable enum, `talks` has no `status` column, and the CFP title replaces the schedule placeholder through `Talk#display_title`.

## Known problems

- **Edits in Avo do not last yet.** The imports overwrite companies, host profiles and talks from the Astro files. Until a page moves, its data is edited in the Astro repo.
- **Avo has no authorization client.** Only admins can open `/admin`, but every admin can edit everything.
- **63 companies whose people spoke are not marked `ruby_product`.** The talks import created most of them from speaker affiliations (Shopify, Stripe, 37signals and others). Each needs one checkbox in Avo to appear on `/startups`.
- **Six startups left `/startups` because nobody from them has spoken:** Patch, Reset, Koah Labs, Checkr, New Relic and Productboard. A talk linked to the company brings it back.
- **13 events have no host.** These are mostly the 2025 workshops, the dinners and the 2026 Day 3 events. Set the host in Avo where one exists; the sync keeps it.
- **One meetup recording has no event.** The July 2024 meetup at Cisco is not on the Luma calendar, so its talks are not imported (`meetup-2024-07`). The Astro `events.js` has two more 2024 events missing from Luma (May and June 2024).
- **Three docs still describe the advent calendar app this was built from:** `setup.md`, `anycable.md` and `production.md`. The README does not link them. `setup.md` and `anycable.md` can go; `production.md` needs a rewrite before the first deploy.

## Before the first deploy

- **`.kamal/secrets` needs Irina's edit.** Agents are not allowed to read or edit that file. Replace `ANYCABLE_SECRET=$ANYCABLE_SECRET` with `LUMA_API_KEY=$LUMA_API_KEY`, and add `LUMA_CALENDAR_ID=$LUMA_CALENDAR_ID`. `config/deploy.yml` already expects both.
- **Rewrite `production.md`** without AnyCable.
- **Decide when Avo becomes the place to edit** for each slice, and turn off its import at the same time, so an import never overwrites an organizer's edit.

## What comes next

In the order of [port-plan.md](port-plan.md):

1. `/meetup`: the hosts grid from `HostProfile`, the upcoming meetups from `Event`, the recordings.
2. `/jobs`: `Job` with the inclusion policy. `Company.identify` and the aliases are ready for the many spellings in `jobs.js`.
3. `/videos` with a `Video` model, which takes `demo_youtube_id` off `Company`.
4. `/news`.
5. The CFP sync into `talks.cfp_id`, `cfp_title` and `cfp_abstract`.
6. Sponsors, with the 2025 archive as rows.
7. The rest of the pages in [port-plan.md](port-plan.md), then the cutover.

## Things that cost time

- **A rewritten migration needs the schema rebuilt.** On an empty database, Rails 8 loads `db/schema.rb` before it migrates, so a migration edited in place does not run. The app has never been deployed, so migrations are still edited in place. Rebuild with `bin/rails db:drop:primary; rm db/schema.rb; bin/rails db:create:primary db:migrate:primary`, then `RAILS_ENV=test bin/rails db:schema:load`, then `bin/rails db:seed`.
- **Restart `bin/dev` after a schema change.** A running server keeps the old column list, and a new enum column fails with "Undeclared attribute type for enum".
- **Every Avo resource needs its controller** in `app/controllers/avo/`, or its pages raise `NameError`.
- **Infrastructure code may not read config classes.** archspec puts `config/configs` in the domain layer, so `Luma::Client` takes its key and calendar id as arguments and `Event::LumaSync` passes them from `LumaConfig`.
- **A Luma date is the event's local date.** A 7 pm Pacific meetup starts on the next UTC day, so match by `Event#local_date`.
- **Active Storage cannot resize an SVG.** `AstroData#public_image` turns an SVG into a PNG before any import attaches it. An attach that fails the resizable check saves nothing and raises nothing.
- **The imports need the `vips` command,** not only the libvips library. Inside the app, Rails blocks the libvips SVG loader, so `AstroData#public_image` runs `vips copy` as a separate process. CI installs `libvips-tools` for it.
- **The specs delete their uploads when the suite ends** (`spec/support/active_storage.rb`); before that, `tmp/storage` grew with every run.
- **Load the Luma key from the Astro `.env` for local runs:** `set -a; . ~/Projects/sfrubycom/.env; set +a`.
