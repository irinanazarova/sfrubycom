# sfruby.com on Rails

The SF Ruby website rebuilt as a Rails app, replacing the Astro static site one page at a time. Each company, person, event and talk is one database record, so a company that hosts meetups, gives talks and sponsors the conference is one row with one logo. Once a page moves here, organizers edit its content in an admin panel instead of a JavaScript file, and the meetups sync from Luma every hour.

- **One record per company.** In the Astro site, one company can sit in six data files under different ids and spellings. Here it is one row, and `Company.identify` finds it by any spelling: "Cisco Meraki HQ" is Cisco.
- **Events sync from Luma every hour.** That's 44 events from the SF Ruby calendar since March 2024. The sync guesses each event's kind, host and conference from its name and date, and a change an organizer makes in the admin panel stays.
- **A speaker is one person across years.** That's 241 talks from the 2025 program, the meetup recordings and the 2026 schedule. A speaker's company, bio and sprite are stored per talk, so each conference keeps its own sprite.
- **Hosts and startups follow from the records.** A host is a company that hosted a meetup or a workshop (18 today). `/startups` lists a company built on Ruby once someone from it spoke (33 today).
- **The 8-bit design system from the Astro site is here.** It's in CSS cascade layers, and Lookbook shows every token.

![The /startups page: 33 Ruby startups on a pixel sky](docs/images/startups.webp)

> [!NOTE]
> The Astro site ([irinanazarova/sfrubycom](https://github.com/irinanazarova/sfrubycom)) stays in production until every page has a Rails twin that matches it in screenshots at 390x844 and 1440x900. `/startups` is done. [docs/port-plan.md](docs/port-plan.md) lists the rest.

In `bin/rails console`:

```ruby
Company.identify("Cisco Meraki HQ").slug # => "cisco"
Company.identify("Chime Financial").name  # => "Chime"
Company.hosts.count                       # => 18
Company.listed_startups.count             # => 33
```

---

## Getting started

1. Install Ruby 4.0, SQLite 3 and libvips (`brew install vips` on macOS). Bun comes with the gems.

2. Clone this repository and, next to it, the Astro site, which the app imports its first data and images from:

   ```sh
   git clone git@github.com:irinanazarova/sfrubycom.git
   git clone git@github.com:irinanazarova/sfrubycom-rails.git
   cd sfrubycom-rails
   ```

   To keep the Astro site somewhere else, set `ASTRO_ROOT` to its folder.

3. Optional: to import the events and the meetup talks, give the app the Luma key and calendar id. Without them, you get the startups, hosts and conference talks only.

   ```sh
   printf 'Luma API key: ' && read -rs LUMA_API_KEY && export LUMA_API_KEY && echo
   printf 'Luma calendar id: ' && read -r LUMA_CALENDAR_ID && export LUMA_CALENDAR_ID
   ```

4. Install the gems, create the database and import the data:

   ```sh
   bin/setup
   ```

5. Run the app, with the background jobs inside Puma:

   ```sh
   bin/dev
   ```

6. Open [localhost:3000/startups](http://localhost:3000/startups). To edit records, sign in at [localhost:3000/auth/sign_in](http://localhost:3000/auth/sign_in) with "Developer Login" as `admin@example.com`, then open [localhost:3000/admin](http://localhost:3000/admin).

When the Astro data changes, pull the Astro checkout and import again:

```sh
bin/rails astro:import
```

The import runs startups, hosts, the Luma sync and talks, in that order. It updates records by slug, so it is safe to run again. Until a page moves here, edit its data in the Astro files: an import overwrites a change made in the admin panel.

## Development

| URL | What is there |
|---|---|
| [/admin](http://localhost:3000/admin) | Avo: companies, hosts, events, talks, people (admins only) |
| [/dev/lookbook](http://localhost:3000/dev/lookbook) | UI previews and the design system tokens |
| [/dev/jobs](http://localhost:3000/dev/jobs) | Mission Control for Solid Queue (admins only) |
| [/dev/letters](http://localhost:3000/dev/letters) | Emails sent in development |

Run the tests:

```sh
bundle exec rspec              # everything except system specs
bundle exec rspec spec/system  # system specs, in headless Chrome
bin/rails lookbook:spec        # every preview renders, every token is documented
```

[AGENTS.md](AGENTS.md) lists the linters and the architecture check.

## Documentation

- [docs/port-plan.md](docs/port-plan.md): what has moved from Astro, the data model and the order of the rest.
- [docs/handoff.md](docs/handoff.md): where the work stands, the decisions behind it and the known problems.
- [AGENTS.md](AGENTS.md): the architecture, the commands and the rules, for people and AI agents.
- [STYLE.md](STYLE.md): the UI and CSS guide.
- [docs/design-system.md](docs/design-system.md): the roles of text and space, for designers.
- [docs/herb.md](docs/herb.md): how the templates use Herb and ReActionView.

## Deployment

The app ships with a production Dockerfile and a [Kamal](https://kamal-deploy.org) configuration (`config/deploy.yml`). It is not deployed yet. Before the first deploy, set `RAILS_MASTER_KEY`, `LUMA_API_KEY` and `LUMA_CALENDAR_ID` in `.kamal/secrets`.

---

Built by [Evil Martians](https://evilmartians.com) for the [SF Ruby](https://sfruby.com) community.
