# sfruby.com

The website of [SF Ruby](https://sfruby.com), the San Francisco Ruby community: the San Francisco Ruby Conference, the monthly meetups, a job board of Ruby and Rails roles, the Ruby startups of the Bay Area, and the talk videos. It is a Rails app. Each company, person, event and talk is one database record, so a company that hosts meetups, gives talks and sponsors the conference is one row with one logo. Organizers edit the records in an admin panel, and the meetups sync from Luma every hour.

- **One record per company, whatever its roles.** Sources spell a company in many ways, and `Company.identify` finds it by any of them: "Cisco Meraki HQ" is Cisco.
- **Events sync from Luma every hour.** That's 46 events from the SF Ruby calendar since March 2024. The sync guesses each event's kind, host and conference from its name and date, and a change an organizer makes in the admin panel stays.
- **A speaker is one person across years.** That's 252 talks from the conferences and the meetup recordings. A speaker's company, bio and sprite are stored per talk, so each conference keeps its own sprite.
- **Hosts and startups follow from the records.** A host is a company that hosted a meetup or a workshop (18 today). `/startups` lists a company built on Ruby once someone from it spoke (28 today).
- **The job board finds its roles.** Every morning the app reads the job boards of Ruby companies, and a model drafts a listing and suggests a decision for each new role. An organizer approves it in the admin panel. [docs/jobs-platform.md](docs/jobs-platform.md) describes the pipeline.
- **Agents can read every page.** Each page has a Markdown version, listed in [/llms.txt](https://sfruby.com/llms.txt).
- **The 8-bit design system is in CSS cascade layers.** Lookbook shows every token.

![The /startups page: Ruby startups on a pixel sky](docs/images/startups.webp)

Until December 2026, this repository held the Astro version of the site. Its last commit is the [`astro-final`](https://github.com/irinanazarova/sfrubycom/tree/astro-final) tag.

In `bin/rails console`:

```ruby
Company.identify("Cisco Meraki HQ").slug # => "cisco"
Company.identify("Chime Financial").name  # => "Chime"
Company.hosts.count                       # => 18
Company.listed_startups.count             # => 28
```

---

## Getting started

1. Install Ruby 4.0, SQLite 3 and libvips with its `vips` command (`brew install vips` on macOS, `libvips-tools` on Debian and Ubuntu). Bun comes with the gems.

2. Clone this repository:

   ```sh
   git clone git@github.com:irinanazarova/sfrubycom.git
   cd sfrubycom
   ```

3. Optional: to import the events, give the app the Luma key and calendar id.

   ```sh
   printf 'Luma API key: ' && read -rs LUMA_API_KEY && export LUMA_API_KEY && echo
   printf 'Luma calendar id: ' && read -r LUMA_CALENDAR_ID && export LUMA_CALENDAR_ID
   ```

4. Install the gems and create the database with the seed data:

   ```sh
   bin/setup
   ```

5. Run the app, with the background jobs inside Puma:

   ```sh
   bin/dev
   ```

6. Open [localhost:3000/startups](http://localhost:3000/startups). To edit records, sign in at [localhost:3000/auth/sign_in](http://localhost:3000/auth/sign_in) with "Developer Login" as `admin@example.com`, then open [localhost:3000/admin](http://localhost:3000/admin).

To start with the site's data as of December 2026, check out the `astro-final` tag in a folder next to the app and import it:

```sh
git worktree add ../sfrubycom-astro astro-final
ASTRO_ROOT=../sfrubycom-astro bin/rails astro:import
```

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

- [docs/jobs-platform.md](docs/jobs-platform.md): how the job board finds, reviews and posts roles.
- [AGENTS.md](AGENTS.md): the architecture, the commands and the rules, for people and AI agents.
- [STYLE.md](STYLE.md): the UI and CSS guide.
- [docs/design-system.md](docs/design-system.md): the roles of text and space, for designers.
- [docs/herb.md](docs/herb.md): how the templates use Herb and ReActionView.
- [docs/backups.md](docs/backups.md): the backups of the database and the uploads.

## Deployment

sfruby.com runs on [Fly.io](https://fly.io) (`fly.toml`), with the database and the uploads on a Fly volume. `bin/fly-deploy` deploys the folder it runs in, uncommitted files included, so run it from a clean checkout of `main`. The secrets are in the Rails credentials (`config/credentials/production.yml.enc`). The repository also has a [Kamal](https://kamal-deploy.org) configuration; [docs/production.md](docs/production.md) is the checklist for a new server.

---

Built by [Evil Martians](https://evilmartians.com) for the [SF Ruby](https://sfruby.com) community, from the [redprints-advent](https://github.com/evilmartians/redprints-advent) template. MIT License.
