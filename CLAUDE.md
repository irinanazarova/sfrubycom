# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Project Overview

SF Ruby Community website (sfruby.com) - a static site for the San Francisco Ruby community featuring conference talks, jobs, startups, and meetups.

## Consult

Call the `consult` tool on the `consult` MCP server before choosing an approach when Evil Martians' experience may affect the choice.

Use it for conventions, tool or design choices, tradeoffs, launch decisions, and known failure modes. Skip mechanical work and general factual lookup.

Pass a one-sentence description of the work. Do not include names, personal circumstances, credentials, customer data, or identifying details. Evil Martians records each query and may read it.

## Tech Stack

- **Framework**: Astro 5.8 with TypeScript
- **Styling**: Tailwind CSS 3.4 with tailwindcss-animate
- **Hosting**: Netlify (static build to `dist/`)
- **Node**: 18+

## Commands

```bash
npm run dev          # Start dev server at localhost:4321
npm run build        # Fetch external data + build (production)
npm run build:dev    # Build without fetching data (faster for local dev)
npm run preview      # Preview production build
npm run fetch-data   # Fetch Luma events data
```

## Architecture

### Data Flow

Content comes from two sources:
1. **Luma API** - Meetup events (fetched via `scripts/fetch-luma-events.js`)
2. **Hand-maintained files** - Jobs (`src/data/jobs.js`), startups (`src/data/startups.js`), meetup recordings (`src/data/meetup-recordings.js`), hosts, sponsors, speakers, schedule; news (`src/content/news.json`) and talks (`src/content/talks.json`)

Luma data is fetched at build time and saved to `src/content/*.json`. The `src/data/*.js` files export this data with helper functions. Everything else is edited directly in the repo — the old Google Sheets plumbing for news/talks and jobs/startups has been removed (jobs in commit `833216b`).

### Directory Structure

- `src/pages/` - Astro page routes (index, talks, startups, jobs, news, photos, about)
- `src/components/` - Reusable Astro components (cards, modals, layout elements)
- `src/layouts/` - BaseLayout.astro and Layout.astro page wrappers
- `src/data/` - JavaScript data exports with helpers (talks, speakers, jobs, startups, sponsors, schedule)
- `src/content/` - JSON data (fetched Luma events; hand-edited news and talks)
- `src/utils/` - TypeScript utilities and type definitions
- `scripts/` - Build-time data fetching scripts
- `drafts/` - Gitignored. Monthly Substack drafts live here as a pair: `substack-YYYY-MM-[month].md` (working draft) and `.html` (paste-ready, since Substack's editor doesn't parse Markdown).
- `src/pages/speakers.astro` - The 2026 lineup in full: a character-select jump index, then one profile card per speaker. Merges two sources on `speakerKey` (`src/utils/cfpTalks.js`): `src/data/conference-2026.js` owns who is confirmed plus the sprite and bio, the CFP feed owns the talk title and abstract. Titles/abstracts are baked in from the `src/content/cfp-talks.json` snapshot. This page and `SpeakerRoster.astro` also refresh from the live API in the browser, but neither is reachable now that `/speakers` redirects, and the homepage schedule has no such refresh: its text changes when the site builds. The 2025 lineup lives on unchanged at `/speakers-2025` (`speakers-2025.astro`), which `/schedule-2025` and `getSpeakerOGMetadata` deep-link into. The 2025 schedule moved alongside it: `schedule-2025.astro`. The 2026 schedule, `src/components/Schedule.astro`, lives on `/2026` (`src/pages/2026.astro`) since December 2026; it was a homepage section during 2026 (`/#schedule`). `/schedule` and `/speakers` 302 to `/2026#schedule` (`/speakers` with `force = true`, since the talk cards carry everything the speakers page did; the page still builds but nothing links to it). After the last block ends the schedule shows no live or dimmed state, so the archive reads as the program it was. It renders `src/data/schedule-2026.js`: one stage, two audiences (`startups` and `household`, labelled "Small teams" and "Big teams" since September 2026; the ids did not change), each talks block tagged with the audience in the hall and carrying the conversation `group` (title, `hosts`, or `hostTbc`) the other audience is in at the same time; keynotes are `audience: "all"`. Day 3, Community day, holds `event` blocks (a time, a place, a line and an RSVP button to the event's own Luma page), with the ask for more community events under them. **The CFP app owns talk titles.** A `title` in `schedule-2026.js` is a placeholder, transcribed from the organizers' sheet, that holds the slot while a speaker's CFP entry still says TBD; a real CFP title always replaces it (`resolveTitle` in `src/utils/speakerProfiles.js`). So a wrong title is fixed in the CFP app, not here, and editing this file changes nothing for a speaker who has already published one. The rule is applied in one place and read everywhere: the slot button, the card it opens and the Markdown twin all print `profile.title`, so no surface can name a talk differently from another. Group titles have no CFP source and do live in the file. Edit the sheet, then this file; the networking section's group list and the schedule both read from it. The card a slot opens leads with the speaker's animated share card, full width across the top, then the talk's day and time (the row you tapped has it, and the card covers the row), the text of the talk, the bio, and a button that downloads the card. The text under the card repeats the title and abstract on purpose: at phone width the card's own type is far too small to read. The card's src is withheld until the dialog opens (`loadCard` in `Schedule.astro`), because every scheduled speaker has a dialog in the homepage's DOM and 20 eager GIFs would be 8MB on first paint. The close button floats over the share card's top-right corner, which every card keeps as open sky. From `lg` up the card is legible, so the time, title and abstract under it are screen-reader only there (`lg:sr-only` in `SpeakerProfile.astro`); phones keep the readable copy. The day tabs switch the day shown (one day at a time; without JS every day renders) and stay pinned under the header at `top-[5.25rem]`, `z-20`; `#dayN`, `?speaker=<key>` and the current conference day select a day. Each talk shows the speaker's sprite (the fighter-grid one). On the conference days the block on stage gets a ruby frame and an "On stage now" plate, the talk in progress is highlighted and finished blocks dim; the blocks carry `data-start`/`data-end` in Pacific time (fixed `-08:00`: November is after the DST switch), and `?now=2026-11-10T10:40:00-08:00` previews the state on any day. Every talk slot is a button that opens the speaker's full card in a native `<dialog>` (`?speaker=<key>` in the URL, so a slot is shareable; a full-width bottom sheet on phones, a two-column card from `md`); the card is `src/components/SpeakerProfile.astro`, the same component `/speakers` renders, so the two can never disagree about a speaker.
- `src/pages/index.astro` - The homepage, since December 2026 about 2027 and the meetup: hero (one centered title stack with the 2027 tickets through `ticketLink2027`; the fighter select's place was briefly a sponsor card, taken out in December 2026, so sponsors reach `/sponsor-2027` from the header, footer and More sheet) → `#recap` (thanks to 2026, KOJI's 13-second loop of the projection-mapped stage (`public/conf-2026-stage.mp4`, silent, plays only in view, from their X post), then the published 2026 talk videos by day, keynotes wide, each opening `/videos?v=<id>`, and a button to `/2026`) → SFJAZZ photo → `#meetup` (`UpcomingMeetups`, the card /meetup leads with) → community strip (jobs, news, Slack). The hero ticker reads "2026 sponsors" until 2027 has its own. **`/2026` is the 2026 conference as it happened**: `PageHero`, `Schedule`, the 2026 sponsor wall, `CompaniesAttending` (past tense, no CTA) and `Crew` (with a `subtitle` prop). **2026 talk videos live in `src/data/videos-2026.js`**, keyed by speakerKey with only the YouTube id and length; titles come from `buildProfiles`. Adding an id puts the talk on the homepage recap, a Watch link on its `/2026` slot and speaker card, a row on `/videos` (event "SF Ruby Conference 2026", in stage order) and a link in the twins. Day 1 was published Dec 1, 2026 and Day 2 on Dec 2, so every 2026 talk is there; when the photos are out, update the "Photos are coming" lines on the homepage, `/2026` and the twins (`llm-content.js`). After adding an id, run `node scripts/fetch-youtube-dates.js`. `TicketsBlock`, `Pier` and `GettingThere` are now rendered by no page; `GettingThere` and `venue-2026.js` come back when 2027 has its hours. What follows describes the 2026 homepage these pieces came from, ordered then hero → `Schedule` → `TicketsBlock` (the three live tiers as cards plus the manager page as a same-weight CTA; placements `tickets-company`, `tickets`, `tickets-day`) → sponsors → `CompaniesAttending` → `Pier` → venue → `GettingThere` → `Crew` → community. The closing "Tickets are on sale" block was replaced by `Crew.astro` in September 2026 (the tickets block after the schedule carries the ask): organizers and volunteers together on one island, from `src/content/crew-2026.json`, which `scripts/fetch-attending-companies.js` writes from the Luma guests: every approved Evil Martian (company answer or @evilmartians.com email) is an organizer whatever their ticket, and everyone else on the "Organizer/volunteer" ticket is a volunteer (the island shows them together), with the same character snapshot as the companies. Everyone is named under the island; only people with a Cloud Card stand on it, on purpose: the organizers nudge the rest to draw one, and each climbs on at the next daily build. `src/data/venue-2026.js` holds the address, the transit lines and the two SFMTA garages with their weekday rates (rendered by `GettingThere.astro` and by the homepage's Markdown twin), checked against sfmta.com in September 2026; the 21 Hayes and 47 Van Ness are suspended in 2026, so do not add them back from older guides, and recheck the garage rate tables before the conference. `SpeakerRoster`, `WhatYouHear`, `ConferenceNetworking`, `TicketLadder` and the closing `IslandNav` were taken off the homepage in September 2026: the schedule section carries the speakers, talks, groups and both ticket buttons, so they repeated it. The first four are now rendered by no page; they are kept in the repo (SpeakerRoster holds the CFP refresh pattern) and can be deleted once the new homepage has settled. **The conference is the San Francisco Ruby Conference, without "Startup", since September 2026**: large sponsors read "Startup Conference" as no hiring value for them, so the positioning is two audiences served on purpose, the startups building on Ruby and the household names running it at scale, with Day 1 AI-heavy and Day 2 AI-light (the days were "AI on Rails" and "The rest of the stack" until mid-September 2026). **Since November 12, 2026 the first screen thanks 2026 and sells 2027**: the plate reads "Year Three · Sep 9, 2027 · SFJAZZ", the gold statement thanks every speaker, sponsor, volunteer and attendee, and the hero CTA, the "You" fighter cell, the dragon and the header's Buy Tickets go to the 2027 Luma page through `ticketLink2027` (`src/data/conference-2027.js`, early bird $199 until Apr 30; same UTM contract as `ticketLink`, `utm_campaign=conf2027`). Everything below the hero still describes 2026. The 2026 statement was "Let's bring programmer delight and Ruby into the future"; the two-audience positioning carries in the schedule lede and the section headings. Keep them on that line, and keep "Startup Conference" out of new copy (the 2025 archive pages and `meetup-2026-06.astro` keep the old name as history). The homepage roster is a 4-speaker teaser whose CTA carries the rest to `/speakers`. In the hero's fighter select a picked speaker shows their talk title, which opens the schedule's speaker dialog (so does a second press on the same fighter); community cameos show their company. On phones the dragon follows the fighter panel so the panel starts on the first screen. The Konami code, or five quick taps on the hero logo, makes every character sprite on the page jump (`.px-konami` in `pixel.css`). **The hero stops short of the fold on laptops on purpose** (`lg:min-h-[calc(100svh-10rem)]`, tighter `lg:` paddings, the recap section's `lg:pt-12`): at 1440x900 the "Thank you, 2026" heading is visible under the ticker without scrolling, which is what tells a first-time visitor the page continues. Re-measure `#recap h2` after touching the hero; a taller hero quietly undoes it. `public/see_you_2027_dragon.png` is the early-bird dragon (`early_bird_dragon.png`, still the source art) with its sign repainted to "See you in 2027!" in Press Start 2P and snapped to the sign's two colors (`schedule_live_dragon.png`, "Schedule is live!", was the 2026 one); it links to the 2027 tickets, top-right of the title art on desktop and in the title stack under the CTA on phones. To change the sign text again, wipe the text box (386x168 at 352,366, fill `#E1BC8C`), set the new lines at 40px, and remap the box to `#E1BC8C` and `#2D1111`.
- `src/components/Pier.astro` - The Pier (clouds.sfruby.com), the pre-conference game, on the same day sky as the hero with balloons, hearts and sparkles around the heading, hot-air balloons over the map and a gold-banded quest log with one item sprite per quest. Everything in it is exported from the live game rather than written here: `public/pier-map-1600.webp` is the game's own OG map (`public/pier-map-detail.webp` is a crop around SFJAZZ for phones, served through a `<picture>` so only one is fetched), the quest list carries the game's real point values, and `public/cloudcard_2026_*.webp` are published Cloud Cards. Refresh them from the game when the quests change; a quest list that disagrees with the game is worse than no quest list. It replaced `ConferenceQuest.astro`, which described the game without showing it.
- `src/components/WhatYouHear.astro` - The two content arguments for a ticket, which are also the two days: Day 1, agentic Rails already in production (Fin, Anthropic, Evil Martians, Order.co, RubyLLM) and Day 2, the authors of the gems in your Gemfile (Solid Queue, GoodJob, Sidekiq, AnyCable, Herb, Ruby core). Talk titles deliberately stay on `/speakers`, where the CFP refresh owns them; this section describes what each person works on, which does not go stale.
- `src/components/CompaniesAttending.astro` - "Ruby companies you'll meet" on the homepage, on the same sky as the hero: every company with two or more conference ticket holders, with the Cloud Card characters those people have published on the Pier, laid out as a cloud: each company is its characters standing under the company name, name and characters sized by head count in four steps, sorted by head count and then by published Cloud Cards (the fetch script sorts after the art download, so a card whose image failed does not count). The islands of four or more people float in rows of three in the middle, the biggest centred in the lowest, with the pairs and threes in a band above and a band below; each row is dealt to alternating ends so its biggest sits mid-row. People on an island stand in even rows of at most seven. A ticket holder without a Cloud Card stands in as a pale silhouette of `public/px-human.png`, the human from the CFP poster (`8bit_cfp.png`) cut from its sky checker and reduced to its native 21x41 grid with a point filter. (Generating a generic attendee through the game's sprite pipeline was tried and rejected: the output was coarser than the real cards and read as a specific man.) Company names drop a trailing Inc/LLC/Ltd/Corp on the islands (`displayName`). Evil Martians, as organizers, stand in the cloud with everyone else (October 2026; they had their own column beside it while the cloud was small), marked by an "Organizers" plate over their island (`ORGANIZER` in `src/data/attending.js`). Sponsors at the Ruby tier and above (`isBoostedSponsor`, read from `conference2026SponsorTiers`, so a new sponsor is boosted without an edit here) stand 1.2x as tall with a name a step larger, and weigh 1.2x in the sort, so they float nearer the middle. Each company sits on a `px-island.png` as wide as its group, wrapped in `w-0 min-w-full` so the sprite's own 598px never widens the cluster. No counts are printed; the figures are the count. Character art is not hotlinked: the fetch script saves each character resized to 128px tall as `public/attending/<slug>.webp` (committed with the JSON, about 8KB each) and the JSON points at those, because the game serves 600KB PNGs and 26 of them was 15MB of images. Data is the snapshot `src/content/attending-companies.json`, written by `scripts/fetch-attending-companies.js` (part of `npm run fetch-data`): it groups every approved Luma guest by their company answer, normalizing spellings so "Cisco, Inc." and "cisco" are one row. Organizers and volunteers count, since a volunteer from another company is that company attending; `NOT_ATTENDEE_TICKETS` and `HIDDEN_COMPANIES` are empty on purpose and are the hooks for excluding a ticket type or a company later. The only answers dropped are the ones that name no company (`NOT_A_COMPANY`: "freelance", "student", "stealth", and friends). It then matches characters from `clouds.sfruby.com/api/characters` by name and by company; a card whose owner's Luma ticket was cancelled ("not going") is skipped, since the card outlives the ticket. The snapshot carries company names, counts, and only the names and images already public on the Pier. **Nothing about this block refreshes in the browser**, so new ticket holders appear only on the next production deploy; the daily 13:00 UTC `.github/workflows/scheduled-build.yml` run is what keeps it current, and `gh workflow run scheduled-build.yml` forces it sooner. Locally, refresh with `node scripts/fetch-attending-companies.js` (needs `LUMA_API_KEY`) and commit the JSON so `build:dev` stays current.
- `src/pages/news/index.astro` - The news page: a single running feed of items from `src/content/news.json`, with search + category filters, rendered as a dense multi-column list. `src/pages/news/rss.xml.ts` generates the `/news/rss.xml` feed from the same data. There are no per-issue archive pages: the old `news/YYYY-MM.astro` monthly pages were retired in favor of the feed (with a `netlify.toml` 301 from `/news/2026-*` to `/news`). The monthly issue still ships on Substack; the site just links to it.

### Key Types (src/utils/types.ts)

- `Startup` - Company info with funding stage, team size, Ruby usage
- `Job` - Job listing with company, location, experience level
- `Talk` - Conference talk with speaker, YouTube link, topic tags
- `Meetup` - Event from Luma with date, location, registration count
- `NewsItem` - News article with category, source, startup reference

### Environment Variables

Required for `npm run build` (data fetching):
- `LUMA_API_KEY`, `LUMA_CALENDAR_ID` - Luma API access

## LLM discoverability (llms.txt and Markdown twins)

Agents and LLM crawlers get the site as Markdown. Three routes serve it, all generated at build time from the same data files the pages render, so nothing here is written twice:

- `/llms.txt` (`src/pages/llms.txt.ts`) is the index; `/llms-full.txt` is every twin concatenated.
- `/<page>.md` (`src/pages/[page].md.ts`) is the Markdown twin of an HTML page: `/index.md` is the homepage (2027 tickets and sponsor packages, the 2026 recap, the next meetups), `/2026.md` the 2026 conference (schedule, speakers with abstracts, sponsors, companies in the room, crew), plus `sponsor-2027`, `manager`, `sponsor-2026`, `meetup`, `jobs`, `startups`, `videos`, `news`, `about`.
- `Accept: text/markdown` on the HTML URL returns the twin (`netlify/edge-functions/markdown-negotiation.ts`; Netlify only, `astro preview` has no edge, so check it on a deploy preview or after the deploy). The function compares q-values, so `text/html, text/markdown;q=0.5` gets HTML; both representations carry `Vary: Accept`. It also sends a `Link: <…/x.md>; rel="alternate"; type="text/markdown"` header with each page, a `rel="canonical"` Link back from each twin, and serves the twin at `/<page>/index.md` too, since Netlify serves `/jobs` as `/jobs/`.
- `public/robots.txt` carries `Content-Signal: search=yes, ai-input=yes, ai-train=yes` (decided December 2026: the site exists to be found).
- **We score these with the Agent Visibility Check** (`curl -H 'Accept: text/markdown' 'https://agent-visibility-check.netlify.app/api/agent-visibility?url=sfruby.com/jobs'`, results cached 15 minutes). One of its ten checks is that the main content ends within the first 100,000 characters of the page as Claude Code's WebFetch reads it (HTML to Markdown, so every link repeats its URL). `/jobs` crossed it at 128 roles; each card now links its posting once (the Apply button) and the copy-link control is a button, not an anchor. `/news` is the next page near the line as the feed grows.

Every page with a twin carries `<link rel="alternate" type="text/markdown">`, added by the page shells from `markdownTwinFor()`.

**Which routes have a twin is decided in `src/lib/markdown-twins.js`; how each is rendered is in `src/lib/llm-content.js`.** To add one: add the route to `TWINS` and a renderer to `RENDERERS` (the build fails on a twin without one). The page shells and the edge function both read `TWINS`, so nothing else is registered by hand. Content the twins share with a page lives in a data module, never inline in the `.astro` file: `src/data/venue-2026.js` (address, transit, garages), `src/data/sponsor-tiers-2026.js` (tiers, stats, reasons), `src/data/manager-email-2026.js` (the approval email). Ticket links in the twins go through `ticketLink("<slug>-md")`, so a purchase that started in an LLM answer shows up in Plausible and Luma like any other placement.

Quick check after `npm run build:dev`: `ls dist/*.md dist/llms*.txt` and `grep -l 'rel="alternate" type="text/markdown"' dist/*/index.html`.

## Key Patterns

- **Static Generation**: All pages pre-rendered; no server-side runtime
- **Minimal JS**: Uses inline `<script>` tags in components for interactivity (modals, filtering)
- **Modal System**: TalkModal, StartupModal, EmailModal components use embedded JavaScript
- **URL Parameters**: Shareable URLs for talks via `?talk=id` query param

## 8-bit Design System (2026 refresh)

The visual language derives from the pixel logo (`public/logo8bit.png`).

- **Tokens**: `src/design/tokens.mjs` is the single source of truth (palette, pixel type sizes, sky ramps, sprite legend). Consumed by `tailwind.config.mjs` and the generator scripts. After editing run `node scripts/sync-tokens.mjs && node scripts/px-gradients.mjs && node scripts/px-sprites.mjs` — never edit `src/styles/tokens.css` (generated) or the `public/px-*.png` assets by hand. The committed `px-*.png` files are losslessly recompressed (about half the bytes ImageMagick writes by default, same pixels); both generators shell out to plain `magick tmp public/<name>.png`, so re-running one inflates its own outputs again. Re-run the optimizer afterwards, or pass `-define png:compression-level=9 -strip`, which recovers most of it.
- **No raw hex outside the registry**: every color must be registered in `tokens.mjs` (including third-party brand colors like `slack`, `linkedin`, `python`). Use Tailwind palette classes (`text-ruby-600`, `bg-slack-500`), generated CSS vars in `<style>` blocks (`var(--dark-500)`, full palette emitted to `tokens.css`), or `import { palette }` for JS/canvas/meta values. `npm run lint:colors` (`scripts/check-colors.mjs`) enforces this and runs before every build; the RubyConfTH microsite and past-meetup slide pages are the only allowlisted legacy exceptions. Hex is the machine source in `tokens.mjs`; everything CSS-facing is emitted as oklch.
- **Components**: `src/styles/pixel.css` holds the `px-*` classes (px-card, px-plate, px-btn, px-dialog and its `px-dialog--gold` frame, px-bubble, px-crenel, px-island-btn, px-night, dithered skies, `px-ground` for a scene's floor, `px-spot` and `px-sparkle` for a featured sprite). The homepage runs morning to night: the day sky at the hero, companies and Pier, `px-sky-grad-sunset` behind the crew, the evening `px-sky-grad-dusk` on the community strip, then the footer (every page): `px-skyline-band` (the generated `px-skyline.png`, Coit Tower, the Transamerica Pyramid, Salesforce Tower) over `px-night`, whose top stop is the skyline's navy, `indigo-900`. Sky heroes scatter three cloud sizes (`px-cloud`, `px-cloud-md`, `px-cloud-lg`) at three depths; the two larger ones are generated procedurally in `px-sprites.mjs`, the ground tile too. `IslandNav.astro` renders island-button rows; `NewsRunner.astro` is the news mini game. `Button`/`Badge`/`SocialLink` carry the pixel chrome — prefer them over hand-rolled markup.
- **Type**: Press Start 2P only for short display strings via `.px-font`/`font-pixel` at the pixel sizes `text-px8/px9/px10`; Martian Grotesk (`font-display`) for long headings; Martian Mono body. Never fake-bold the pixel font.
- **Docs**: `/design-system#pixel` renders the palette live from the token source.

## Writing Rules (site copy)

Distilled from the September 2026 copy pass on the homepage, when every section was rewritten with Travis's notes. They apply to every page, every email template, and every data-file blurb.

1. **Say it once.** If the next section says it, cut it here. The line "a ticket also unlocks your character on the Pier" went from the companies block because the Pier block under it says exactly that.
2. **No instructions for what the reader can see.** "Tap a talk to see the speaker" went; a talk that opens a card needs no caption. Buttons say what they do, in two or three words.
3. **State the rule, not the mechanism.** "This list is automated: two tickets from one company put it here" replaced a description of how the snapshot is built.
4. **Numbers only where they change a decision.** Prices, dates, walking minutes, garage rates: yes. "43 engineers and founders between them": no.
5. **One idea per sentence, and cut the clause that explains the clause.** "One stage, two audiences." went because the sentence after it already showed the two audiences. Sentences end; the next one starts. No semicolons, no em dashes, no "not X but Y".
6. **Plain verbs.** Never: land / lands (as in "titles land here"), unlock, leverage, journey, elevate, delve, genuinely, deliberately, actually, just, "the point is". Use: appear, come, get, is.
7. **Labels are nouns.** "Tickets", "Getting there", "The schedule", "In by 9 am, out by 7 pm". A label never carries a colon-explainer ("Early bird: in 6 to 9 am, out by 7 pm" became the line above).
8. **Talk to the reader as a colleague.** A question is fine when it is the reader's own question: "Need company sign-off to attend?" Then answer it in one line and give the button.
9. **Names are the names.** SFJAZZ (never SF Jazz), Small teams and Big teams, AI-heavy and AI-light, San Francisco Ruby Conference, Evil Martians. A company standing on an island is its name without Inc/LLC.
10. **Sources and caveats are one short line at the end.** "Rates from SFMTA, September 2026." Never inline, never a paragraph.
11. **Cut what a reader would skip.** Thank-you filler, "so far", "between them", "the whole argument", "here is", restating the heading in the first sentence.
12. **The email a reader forwards is written for forwarding.** Short subject with the price, the cost in the first paragraph, three or four bullets, brackets for what they fill in, nothing to edit out.

## Data Quality & Editorial Conventions

These rules apply to all content edits (jobs, talks, news, startups, meetup recordings, drafts).

### Verify names against authoritative sources

- **Speaker names**: rubyevents.org is canonical. Match its spelling exactly (recent corrections: "Sergy Sergyenko", "Ronan Potage", "Anonoz Chong").
- **Project / gem / library names**: confirm via `rubygems.org/api/v1/gems/<name>.json`, the speaker's GitHub, or the project landing page.
- **YouTube auto-captions mangle Ruby vocabulary.** Past mishears that almost shipped: "Reagance" → **Ragents**, "ametronet-js" → **garnet-js**, "Ubloud" → **ubicloud**, "gem.cop" → **gem.coop**. If a captioned name looks like an English word, assume it's wrong and verify. Prefer URLs/repo names shown on-screen over caption transcriptions.

### Ruby ≠ Rails

Several major Ruby companies don't use Rails. Don't say "Rails" when you mean "Ruby":

- **Stripe** — Sinatra + internal framework. Not Rails.
- **Ubicloud** — Roda. Not Rails.

Use "Ruby-based" when mixing Rails and non-Rails companies. Use "Rails" only when confirmed via the company's tech blog or current job postings.

### Editorial voice for SF Ruby copy

When writing news, social posts, or homepage copy: lead with what Ruby **IS** (winning, dynamic, shipping, growing), not what it isn't. Avoid the "Rails is dead" trope in any form — even ironic subversion centers the frame we're trying to displace.

## Maintenance Workflows

### Jobs board audit (`src/data/jobs.js`)

Audit URLs monthly alongside the News refresh. Stale listings erode site credibility.

- **Content-check, don't trust HTTP status.** Greenhouse, Ashby, and Thatch return 200 even for closed jobs — grep the response body for "Job not found", "Sorry, we couldn't find", or "page you're looking for isn't here".
- **JS-heavy career pages** (Whop, Persona, CompanyCam, Chime) defeat WebFetch. Use Playwright MCP, then evaluate `document.body.innerText` or extract `/jobs/` anchors.
- **Replace, don't just remove.** When a listing closes, check the same company's careers page for an equivalent Ruby/Rails opening and swap in-place. Drop entirely only if no equivalent exists.
- **Keep a paper trail.** Move closed listings to commented-out blocks at the bottom of `jobs.js` under the `ARCHIVED` header.
- After deploying, re-content-check every outbound job URL on prod.
- **New listings post to #jobs in the SF Ruby Slack by themselves.** `.github/workflows/jobs-to-slack.yml` runs `scripts/post-new-jobs.mjs` on every push to main that touches `jobs.js`: it posts each id that was not there before the push, one line per job linking to `/jobs#<id>`, after waiting for the card to be on the live site. Edits to an existing listing post nothing; a replacement with a new id posts. The webhook is the `SLACK_JOBS_WEBHOOK` repo secret; dry-run with `node scripts/post-new-jobs.mjs <base-sha>`.
- **A daily scan shortlists new roles, a review job drafts them, a person merges.** `.github/workflows/scan-job-boards.yml` runs `scripts/scan-job-boards.mjs` against every Greenhouse, Ashby and Lever board `jobs.js` links to (archived and waitlisted ones too) and comments the Ruby/Rails roles it has not reported before on the open `job-candidates` issue. Its `review` job (claude-code-action on Sonnet, `CLAUDE_CODE_OAUTH_TOKEN` secret) then takes up to 15 unticked candidates a day, applies the inclusion policy below and edits the two jobs data files; `scripts/job-review.mjs` and plain git around it open or extend one `jobs-review-<date>` PR, tick the candidates and comment ADD / HOLD / SKIP with a reason. A candidate whose text cannot be read stays unticked for the next run; only an ATS answering 404 or leaving a role off its board counts as closed. The model has no shell and no GitHub access (the postings are untrusted text), and every edit outside `jobs.js` and `jobFacets.js` is thrown away before the build. Nothing reaches the board until that PR is merged. A company outside those three ATSs is invisible to the scan. **`src/data/job-watchlist.js` is the scan's list of Ruby companies `jobs.js` has never linked to**, one board URL each with the posting that confirmed Ruby. It was seeded in October 2026 from usingrails.com's US list: a company qualifies when its own engineering posting puts Ruby or Rails in its stack, open now or archived in the Wayback Machine since 2023. Ruby as one language in a list, or "payment rails", does not count. Add a company there to have the scan watch it; being watched puts nobody on /jobs.

- **Every Ruby posting on these boards is archived in the private `irinanazarova/ruby-jobs-archive` repo**, listed or not: its text, the day we found it and the day we found it gone, plus each board's daily counts. Its daily job checks this repo out and imports `scripts/lib/job-boards.mjs` (board readers, board list, classifiers), which `scan-job-boards.mjs` shares, so a change to that module changes both jobs, and its exports must stay free of npm dependencies. The job's summary also lists roles still on /jobs that their board no longer has, which the monthly audit wants.

### Inclusion policy (who gets on /jobs)

A Ruby/Rails role qualifies when it passes **one** of these, and is in California (in-person) or US-remote. The public version is `src/components/PostingRulesModal.astro`; keep the two in sync.

1. **The company supports the community:** a 2026 conference sponsor at Emerald tier or above (`conference2026SponsorTiers`), a 2027 sponsor on a package with job board postings (`sponsors2027` in `src/data/sponsor-tiers-2027.js`: Pickaxe, Ruby or Emerald), or an SF Ruby meetup host (`src/data/hosts.js`). Travel, Community and Media sponsorships do not qualify. Late-stage companies get on only this way.
2. **The role is entry-level or junior,** at any company.
3. **The company is early-stage,** primarily Bay Area: before Series C, under a $1B valuation, and not PE-owned, acquired or public. Hitting any of those makes it late-stage.

A real Ruby/Rails role that fails only this policy goes in the `PENDING SPONSORSHIP` comment block in `jobs.js` (no personal names), so it can go live if the company sponsors or hosts.

**A Rails role is one that works in a Ruby or Rails codebase the company's product runs on.** Rails named beside Go or Node, or "Ruby on Rails or a comparable framework" at a Rails company, counts (chip `Polyglot` when the role splits its time). Ruby as a nice-to-have on work outside that codebase (a Python data pipeline, a React Native app) does not. The first automated review skipped Chime's Rails-and-Go infrastructure roles and Apollo.io's Rails-and-Node backend role under a stricter "main stack" reading; that reading was wrong.

**Entry-level roles are highlighted everywhere a job appears.** `isEntryLevel` (`src/utils/jobFacets.js`) reads the title (intern, new grad, junior, early career) or an explicit `entryLevel: true` on the record, for a role whose title does not say it (Ascend's "Software Engineer" asking 1 to 3 years); `entryLevel: false` overrides the title. /jobs gives them a green "Entry level" badge, sorts them right after sponsors, and puts an "N entry-level roles" button in the hero; `/jobs?level=entry` opens the board filtered to them. The #jobs Slack post lists them first, tagged, with that link. The review job sets the flag.

**/jobs pins the 2026 sponsors, Emerald and up, and the 2027 sponsors whose package includes job postings** (`isJobBoardSponsor` in `src/data/sponsors.js`, read from `conference2026SponsorTiers` and `sponsors2027`). A 2027 sponsor is pinned from the day it is added to `sponsors2027`; a tier name that is not in `sponsorTiers2027` fails the build. A job's `sponsorId` only names its company record, which lives in the 2025 `sponsors` archive, so it no longer decides pinning.

### Job matching chips (`chips` on each job record)

Every job carries a hand-curated `chips: [...]` array, rendered as pills on the card so an applicant can scan the factors they match on. Chips are **manual, not parsed** — regex over-tags (e.g. "we use AI tools" is not an AI/ML role). Add or refresh them whenever you add or edit a listing.

**The controlled vocabulary lives in `CHIP_KIND` (`src/utils/jobFacets.js`).** Add a new label there first (pick its kind), then use it. Three kinds, styled distinctly and displayed focus → stack → signal:

- **focus** — what kind of work it is: `Fullstack`, `Backend`, `Frontend`, `Platform`, `Infra`, `DevOps`, `Data`, `AI/ML`, `Security`, `Payments`, `Product Eng`, `Mobile`.
- **stack** — the *differentiating* tools they'll actually use: `Hotwire`, `ViewComponent`, `Packwerk`, `Sidekiq`, `React`, `React Native`, `Vue`, `Next.js`, `TypeScript`, `GraphQL`, `PostgreSQL`, `MySQL`, `ClickHouse`, `Kafka`, `Terraform`, `Go`, `Roda`.
- **signal** — deal-makers / breakers: `Polyglot`, `Founding role`, `AI-native`, `Mentorship`, `High compliance`, `Open source`, `Profitable`, `Public benefit`.

**How to pick chips for a posting (aim for 3–5):**

1. Read the posting's stack line and "what you'll do" — chip only what *differentiates* this role. Skip the obvious: **Rails/Ruby is never a chip** (every listing is Rails), and don't chip generic Postgres/AWS unless it's a notable part of the pitch.
2. One or two **focus** chips capturing the actual work (a "Software Engineer, Backend" on an ad platform → `Backend` + `Data`, not `Fullstack`).
3. One to three **stack** chips for the tools an engineer self-selects on: Hotwire vs React frontend, Sidekiq, Packwerk (modular monolith), GraphQL, non-default DBs (ClickHouse), or a non-Rails runtime (`Roda`, and pair with the fact it's not Rails).
4. **signal** chips only when genuinely present and decision-relevant: `Polyglot` when Ruby is one-of-several backend languages (this is the Verse-Medical filter — Ruby listed alongside Python/Go/Node), `Founding role`, `High compliance` (HIPAA/PCI/SOC), `Open source`, `Profitable`, `Public benefit`, `AI-native` (AI tooling *expected in the workflow*), `Mentorship` (leads/staff who mentor).
5. Prefer fewer, high-signal chips over a full stack dump. Two chips on a thin posting is fine.

After editing, `npm run build:dev` (a validation snippet can assert every chip is in `CHIP_KIND`), then eyeball the `/jobs` cards at 390x844 — the chip row must not push the card past 3-per-screen density or cause horizontal overflow.

### Ticket links: UTMs and the Plausible "Ticket click" goal

Every link to the Luma ticket page goes through `ticketLink(placement)` and `ticketEventClass(placement)` from `src/data/conference-2026.js`, never a raw `LUMA_URL` href. `ticketLink` appends `utm_source=sfruby-<placement>&utm_medium=site&utm_campaign=conf2026` (Luma keeps only `utm_source` per registration, so the placement lives there); `ticketEventClass` adds the `plausible-event-name=Ticket+click plausible-event-placement=<placement>` classes that the already-loaded `tagged-events` Plausible extension turns into a custom event with a `placement` property. No click script is needed. Placements are short kebab-case names for where the link sits (`hero`, `header`, `ladder`, `pier`, `schedule`, `schedule-day`, `team`, `manager-email`); add new ones freely. In Plausible the goal is the custom event `Ticket click`, and `placement` must be listed under Site settings → Custom properties to be a breakdown. Quick check after a build: `grep -o 'utm_source=sfruby-[a-z-]*' dist/index.html | sort | uniq -c` lists every tagged placement on the homepage.

### Speaker share cards (`public/speaker-card/*.gif`)

One animated 1280x720 card per speaker, for them to post when they announce their talk: the talk title, when it is on, the abstract, and their pixel character on an island under drifting clouds. JP Camara made the first one by hand and posted it; this generates the rest from the same data the site renders.

**The cards keep themselves current.** `.github/workflows/speaker-cards.yml` runs every hour: it refreshes `src/content/cfp-talks.json`, renders the cards whose content changed and pushes both straight to main with no review, and that push deploys the site. A speaker's edit reaches the site and their card within about an hour, typos included. Most runs find nothing and install nothing. Turn the workflow off after the conference (`gh workflow disable speaker-cards.yml`). A failed run is the alarm: a bad feed (an outage, an empty feed, more than a quarter of the talks gone) stops it before anything is committed, and `scripts/check-cfp-feed.mjs` fails it on a CFP name matching nobody on the roster or a real title `isRealTitle` rejected.

To render by hand: `node scripts/fetch-cfp-talks.js`, then **`npm run speaker-cards`** (add speaker keys to do just those, `--changed` for only the out-of-date ones, `--png` to also keep a still frame). Skip the fetch and it redraws the old text. Needs ffmpeg and the chromium Playwright downloads (`npx playwright install chromium`). It is not part of `npm run build`, so a chromium or ffmpeg failure can never block a deploy. A change to the template needs a full run, because `--changed` compares content only.

- **A card shows only while it matches the site.** The generator records a hash of what each card prints (title, abstract, time, name, keynote, sprite) in `src/content/speaker-card-hashes.json`. At build time `speakerCardHref` (`src/utils/speakerCard.js`) compares it to the content the site is about to print, and a mismatch shows the sprite with no download button until the card is rendered. Sharing `buildProfiles()` only ever made the two agree on which source wins; they read that source at different times. The hash covers the inputs because the GIF's bytes can't answer this: all 20 cards changed bytes between September and November with the same pixels.
- **Content is `buildProfiles()`**, the merge `/speakers` and the schedule card already read. The CFP app owns the titles here too. A speaker with no CFP abstract gets their roster bio.
- **The workflow renders on Linux, and the older cards were rendered on a Mac.** They differ by 12 to 15% of pixels, all of it type metrics and smoothing: the same design, slightly wider pixel type. A character missing from Press Start 2P falls back to another font, and Linux drew the non-breaking hyphen as a speck, so `posterTitle` maps it to a plain hyphen. Look at the frame if a title carries unusual punctuation.
- **`scripts/speaker-gif-template.html` is the frame.** The generator serves it over a static server rooted at `public/`, so its font and sprite URLs are the production ones, then steps `window.setFrame(i)` and screenshots each frame. Nothing animates on a timer, so two renders with the same tools match byte for byte; a new ffmpeg or browser changes the bytes.
- **Every size on the card is measured, after `document.fonts.ready`.** Press Start 2P measures nothing like the fallback face, and fitting before it loads put nine-line titles on the long cards.
- **All motion stays in the right third**, clear of the text column. ffmpeg stores only the rectangle that changed between frames, so a still left column is the difference between a 400KB card and a 1.6MB one. Keep it that way when editing: a drifting cloud behind the title costs four times the file size and covers the words.
- **Sprites are sized by height, never width.** They share a height (240px inside a 256 box) but run from 118px to 204px wide, so sizing on width draws one speaker twice the size of another.
- The download button on the card appears only when the card is current (`src/utils/speakerCard.js`), so a speaker added since the last run has no broken link.

### Deploy previews are opt-in

Netlify builds a deploy preview only for PRs that ask for one (`scripts/netlify-ignore.sh`, wired through `ignore` in `netlify.toml`); a preview for every content PR was more compute than review. Ask for one by adding the **`preview`** label on GitHub and then pushing (Netlify only builds on a push, so a label added afterwards needs a push or a "Retry" in Netlify), or without touching GitHub: name the branch `*-preview`, or put `[preview]` in the head commit message. Production and branch deploys are never skipped.

### Verifying changes locally

- `npm run build:dev` — fast syntax check without env vars or external fetch. Use this after editing data files.
- `npm run build` — full build, requires Sheet/Luma env vars.

### Mobile experience review (run after any layout/card/list change)

Most of our traffic is mobile, and the site should feel like a native iOS app, not a desktop page shrunk down. Default to designing the mobile layout first, then widening for desktop with `sm:`/`lg:` modifiers. Reuse desktop structure on mobile only when it genuinely fits.

After changing any card, list, or content layout, review it with Playwright MCP at 390x844 against this checklist:

- **Vertical density.** Cards/rows should not waste height. Measure: aim for 3+ list items visible per screen. The classic trap (which bit `/jobs`): a desktop multi-column horizontal `flex` (logo │ content │ action) forced onto mobile starves the middle column to ~140px, so meta chips that should flow as a horizontal wrapping row instead stack vertically and wrap internally. Fix by stacking columns on mobile (`flex-wrap` + a `w-full` action row, or `flex-col sm:flex-row`) so content gets the full width. Verify by measuring `.getBoundingClientRect().height` before/after.
- **Touch targets.** Interactive elements ≥ 44x44px (iOS HIG). For a control that has to stay small on screen (an inline link, a 16px icon), add `.tap-hit` (`global.css`), which centers a 44px `::before` hit box on it without moving layout, on touch screens only (`pointer: coarse`); it uses `::before` because some controls already use `::after` for a tooltip. Don't use it where neighbours sit closer than 44px apart: give those real height instead, as the footer links do on phones. Buttons full-width or comfortably wide; don't rely on hover-only affordances (touch has no hover, e.g. the copy-link is forced visible under `max-width: 1023px`).
- **Native-feel details.** Momentum scroll not trapped in inner scrollers (`overscroll-behavior: contain` on sheets); sticky bars use `backdrop-blur` and sit at the right z-index; respect safe-area insets on notched devices (`env(safe-area-inset-*)`) for any fixed bottom bar; no horizontal overflow (assert `document.documentElement.scrollWidth <= innerWidth`). Keep the brand fonts (Martian Grotesk/Mono); don't swap to a system stack.
- **Tap feedback.** Primary actions give a pressed state (use the global `.tap-press` helper, which only fires on `(hover: none)` touch devices). The global tap-highlight flash is already suppressed in `global.css`.
- **No layout shift / starved text.** Titles shouldn't wrap to 3+ lines from a squeezed column; long values (salary, location) shouldn't break mid-word.

Take a screenshot and actually look at it. Numbers confirm density; eyes confirm it reads like an app.

### Mobile chrome architecture (tab bar + sheet)

The mobile experience has native-style chrome modeled on the iOS 26 "Liquid Glass" tab bar. When adding pages or fixed/sticky UI, respect its z-index contract:

- **Bottom nav** (`src/components/BottomNav.astro`): a floating frosted-glass **pill** plus a detached accent **CTA circle**, mobile-only (`lg:hidden`), `ogplus:hidden`. It is the **sole mobile nav** (the hamburger was removed). The pill (`#bottom-nav`) holds four primary tabs (Home / Meetup / Slack / Jobs) **+ a "More" tab** that opens a bottom-sheet menu (`#more-sheet`) for the overflow destinations (Videos / Startups / Sponsor / News / About). The detached ruby circle (`#join-fab`) is the Join CTA. **No horizontal scrolling** (overflow lives in the More sheet, so every destination is discoverable). The `.bottom-dock` wrapper is `pointer-events-none` with the pill/circle `pointer-events-auto`, so the transparent margins stay tappable to the page; content scrolls under the glass. Tabs are data-driven (`tabs` + `moreItems` arrays); **display/visibility come from utility classes** (`flex lg:hidden ogplus:hidden` on the dock) so the hide variants win the cascade over the scoped glass styles. Icons are **Phosphor** via `astro-icon` + `@iconify-json/ph` (`ph:<name>-light` idle, `-fill` active), inlined at build (no client JS). Pages give content bottom clearance with the `pb-tabbar` body class (`5.25rem`, tuned to the floating pill height + lift). **The site has three page-shell patterns and the nav must be in all of them:** `BaseLayout.astro`, `Layout.astro`, and the standalone pages that build their own `<body>` (`index.astro`, `sponsor-2026.astro`). A new top-level page that defines its own `<body>` must import `BottomNav`, add `pb-tabbar` to the body, and use the `viewport-fit=cover` meta (so safe-area insets resolve).
- **More sheet** (`#more-sheet` + `#more-backdrop`): an iOS bottom sheet (rounded top, grab handle, drag-to-dismiss, dim backdrop, Escape/backdrop close, body scroll-lock). Backdrop `z-50`, sheet `z-51`.
- **Jobs filter sheet** (`/jobs`, `#filter-panel` + `#filter-backdrop`): same bottom-sheet pattern. Backdrop `z-45`, sheet `z-46`, above the nav so the sheet covers it. Reuse this pattern for any future mobile sheet.

The hamburger trigger (`#mobile-menu-button` in `Header.astro` / `Navigation.astro`) is hidden on every viewport; desktop uses the inline horizontal `<nav>`, mobile uses the glass nav. The desktop row holds seven links plus the CTA (`space-x-5`, `xl:space-x-8`); Speakers, Startups and About were taken out of `Header.astro`'s `navItems` on purpose in September 2026 (Conf 2026, formerly Schedule, links every speaker; the three live in the footer and the mobile More sheet). Eight links is the ceiling beside the logo at 1024px, so measure `header nav` against the logo at 1024 and 1280 before adding one.

z-index ladder (mobile): page stickies `≤ z-30` < bottom nav `z-40` < jobs filter sheet `z-45/46` < More sheet `z-50/51`.

Quick check (390x844): `document.getElementById('bottom-nav')` exists and is visible; the More tab opens `#more-sheet`; at full scroll the lowest content link clears `.bottom-dock`; no horizontal overflow. Or just run `npm run qa`.

### Header logo contrast (`darkHero` contract)

`Header.astro` (the `BaseLayout` shell) starts as a **transparent** header with the **white** logo, then swaps to a solid white header with the **dark** logo once scrolled past 50px. That transparent/white-logo state only reads on a **dark hero**. A `BaseLayout` page whose top section is light (`bg-white`, `bg-gray-50`, `from-gray-50`, etc.) must pass **`darkHero={false}`**, which starts the header solid with the dark logo so the logo isn't invisible on a light background at the top.

The only page currently marked `darkHero={false}` is `404`. Every other `BaseLayout` page keeps the default `darkHero={true}`, most of them because they open with `PageHero` (below). `Navigation.astro` (the `Layout` shell) always uses the dark logo on a solid header, so it is unaffected.

**Inner pages open with `src/components/PageHero.astro`**: the homepage's day sky (`px-sky-grad-day`) with pixel clouds, an optional `px-plate` label, the gold pixel title with the ink shadow, a one-line lede and a slot for the page's stats and buttons, then a crenel into the next section (`next` is its background color). It is on `/jobs`, `/jobs/post`, `/meetup`, `/videos`, `/news`, `/about`, `/startups`, `/photos`, `/host`, `/contact`, `/manager`, `/team` and `/sponsor-2026`. A new inner page uses it rather than a hero of its own. It is compact on phones on purpose (`compact` trims it further for `/videos` and `/news`): measure the content's top at 390x844 before making it taller.

When adding a `BaseLayout` page, check the first section's background and set `darkHero` accordingly. QA: at 390x844, the header logo must be legible at scroll-top (`.header-logo-white` visible only over a dark hero; otherwise `.header-logo-dark` on a solid header).

### Anchor scrolling across pages (`HashScroll`)

`global.css` opts into native cross-document view transitions (`@view-transition { navigation: auto }`). Chrome runs one on same-origin navigation and **drops the fragment scroll while it does**, so a link from another page on the site (`/speakers#peter-zhu`) lands at the top of the destination with the hash still in the URL. A cold load of the same URL has no transition and lands correctly, which is why `npm run qa`'s deep-link check never caught it: that check only cold-loads.

`src/components/HashScroll.astro` does the jump itself, on `pagereveal` and again after load, and backs off once the reader has scrolled. It is rendered by `BaseLayout`, `Layout`, and the standalone shells (`index.astro`, `sponsor-2026.astro`) — a new page shell must include it, the same way it must include `BottomNav`.

`src/components/SectionLinks.astro` (homepage only, mounted next to `HashScroll`) adds a copy-link button beside every `main section[id]` h2 at runtime, so any block can be shared as `/#<id>`; a new section with an id and an h2 gets one without being edited.

A page that steers the hash itself passes **`hashScroll="manual"`** to its layout, so two handlers never race for the scroll position. Currently manual: `jobs/index` (its own converge loop, which lands with a header-aware offset) and `schedule-2025` (`#day1`-`#day3` select a tab, `#talk-id` opens a modal). Slide decks on `PresentationLayout` never had it.

### Mobile regression check (run after any header/overlay/sticky change)

There is no hamburger menu on mobile; the floating glass nav is the only mobile nav (the `#mobile-menu-button` is hidden on all viewports). Page-level `sticky`/`fixed` bars must stay `≤ z-30` so they sit below the bottom nav (`z-40`), jobs filter sheet (`z-45/46`), and More sheet (`z-50/51`).

Verify with Playwright at 390x844 for each top-level route (`/`, `/jobs`, `/videos`, `/startups`, `/about`, `/news`, `/sponsor-2026`):

1. `#bottom-nav` exists and is visible (pill + `#join-fab` circle); the More tab opens `#more-sheet`.
2. `#mobile-menu-button` is not visible; `#bottom-nav` is not visible at `≥ lg`.
3. No horizontal overflow: `document.documentElement.scrollWidth <= innerWidth`.
4. Header logo is legible at scroll-top (see `darkHero` contract above).

Run the committed sweep with **`npm run qa`** (`scripts/qa-mobile.mjs`): it builds, spawns `astro preview`, then checks every route at 390x844 and 1440x900 for horizontal overflow, bottom-nav presence (`>= MIN_TABS`, counting the More button) / desktop hiding / hamburger absence, header-logo legibility (asserted against each page's `data-dark-hero`), and cold-load deep links (`/jobs#id`). Screenshots land in `.qa-shots/` (gitignored); it exits non-zero on failure. Point it at a running server with `BASE_URL=… npm run qa`. (Requires the chromium binary once: `npx playwright install chromium`.)

## Allowed Tools

- **Playwright**: Using Playwright MCP or browser automation is allowed for testing and visual inspection of the site
