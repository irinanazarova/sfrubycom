# Redprints: Advent calendar

This is a _redprint_ ("a blueprint from Mars") of an advent calendar app built with Ruby on Rails, Hotwire, [Herb](https://herb-tools.dev) (ReActionView) and [AnyCable](https://anycable.io).

Each day of December opens a question. People answer it, read the answers of others, comment, and react. Use it for a team, a community, or a group of friends.

<br/>

<img src="https://cdn.evilmartians.com/badges/logo-no-label.svg" alt="Evil Martians logo" width="22" height="16" /> <b>Redprints Advent</b> is built by <b><a href="https://evilmartians.com/">Evil Martians</a></b>, an American design and engineering consultancy for <b>developer tools, AI, and cybersecurity startups</b>.

## Features

- A calendar of 24 or 31 days. A question opens at midnight in the app time zone.
- Answers and comments with rich text and images (Lexxy), reactions, mentions (`@name`).
- Live updates: new answers, comments, reactions, typing indicators, and who is on the page (AnyCable).
- Notifications in the app and by email: reactions, comments, mentions, new answers from the people you follow, a daily digest (Noticed).
- Translations with an LLM: content in any language, a "Translate" button for the reader's language (RubyLLM).
- AI cover images for questions (with your style references).
- Sign-in with GitHub, Google, magic links, or invitations.
- An admin panel (Avo): questions, answers, users, invitations, impersonation.
- A UI in several languages (English, Russian, Spanish by default).
- **A design system**: one theme file for the brand, design tokens with roles (text, spacing, colors), and a Design System section in Lookbook that shows each token with its purpose, value, and usage ([docs/design-system.md](docs/design-system.md)). Linters and specs to keep the templates on the tokens.
- **Ready for AI agents**: `AGENTS.md` with the architecture and the rules, and skills for the stack installed with [rails-hyperdrive](https://github.com/rails-hyperdrive/rails-hyperdrive).

## Requirements

- Ruby 4.0
- SQLite 3

The other tools (Bun for the template linter, the AnyCable server) come with the gems.

## Development

### Installation

Install the dependencies and prepare the database:

```sh
bin/setup
```

Run the app (Puma with the AnyCable server and the background jobs inside):

```sh
bin/dev
```

Go to [localhost:3000](http://localhost:3000) and check it out!

To develop in Docker, see [.dockerdev/README.md](.dockerdev/README.md).

### Running tests

We use RSpec. Run the tests:

```sh
bundle exec rspec
```

System tests are excluded by default. Run them as follows:

```sh
bundle exec rspec spec/system
```

Check the Lookbook previews:

```sh
bin/rails lookbook:spec
```

### Logging in

In development, click "Developer Login" and type any email. The seeds (`db/seeds.rb`) have several users; `carol@example.com` is an admin.

### Admin panel

The [Avo 4](https://avohq.io) admin panel is at [localhost:3000/admin](http://localhost:3000/admin). Only admins (`admin: true`) can open it.

### Lookbook

We use [Lookbook](https://lookbook.build) for UI previews. The previews are in the `lookbook/` folder. Lookbook is at [localhost:3000/dev/lookbook](http://localhost:3000/dev/lookbook). Its Design System section shows the tokens: typography, spacing, colors, sizes, radius, layout, and effects.

### Emails and jobs

- Emails in development: [localhost:3000/dev/letters](http://localhost:3000/dev/letters) ([letter_opener_web](https://github.com/fgrehm/letter_opener_web)).
- Background jobs (Mission Control, admins only): [localhost:3000/dev/jobs](http://localhost:3000/dev/jobs).

### AI agents

The project is ready for AI coding agents (Claude Code and others). `AGENTS.md` has the architecture, the commands, and the rules; `STYLE.md` has the UI rules.

[rails-hyperdrive](https://github.com/rails-hyperdrive/rails-hyperdrive) installs skills for the gems of the app into `.claude/`. The gems ship the skills themselves, so the skills match the versions in the bundle:

| Source gem | What it installs |
|---|---|
| `layered-rails-skills` | The `layered-rails` skill, the `/layered-rails-*` review and analysis commands, the `layered-rails-reviewer` and `layered-rails-planner` agents |
| `anycable-rails-core` | The `anycable-rails` skill: real-time features, configuration, troubleshooting |
| `anyway_config` | The `anyway-config` skill: configuration classes, secrets, tests |

The bundler plugin (`plugin "bundler-hyperdrive"` in the Gemfile) installs the skills of a new gem on `bundle install`. After `bundle update`, run `bin/rails hyperdrive:sync` to update the installed skills (it keeps the files that you changed). `.hyperdrive/config.yml` turns off the skills that you do not need, and `.hyperdrive/lock.yml` records what is installed.

The project also has its own skills:

- `advent-setup` (`.claude/skills/advent-setup`): it helps you turn the redprint into your app (see below);
- `advent-specs` (`.claude/skills/advent-specs`): how to write specs in this app (the layers, each spec type, the test tooling, flaky specs). Extend it with your own conventions.

## Setting up

> [!TIP]
> Read [docs/setup.md](docs/setup.md) for a step-by-step guide to turn this redprint into your app. AI agents can use the `advent-setup` skill (`.claude/skills/advent-setup`).

We use [Anyway Config](https://github.com/palkan/anyway_config) for configuration. A setting comes from a YAML file in `config/`, from Rails credentials, or from env variables. Examples below use credentials; the env variable for `github.client_id` is `GITHUB_CLIENT_ID`.

### The advent

The global settings are in `config/app.yml`:

```yml
app_name: "My Advent"
time_zone: "Europe/Berlin" # a question opens at midnight in this zone
advent_days: 24            # 24 or 31
# advent_year: 2026        # default: the current year
content_locales: [en, es, de]
oauth_registration: open   # open, domains, or closed (invitations only)
```

The UI languages are in `config/application.rb` (`config.i18n.available_locales`), with a file for each language in `config/locales`.

### Authentication

Users sign in with OAuth ([omniauth](https://github.com/omniauth/omniauth)), magic links, or invitations from an admin. GitHub and Google are on when their credentials are set:

```yml
github:
  client_id: <client-id>
  client_secret: <secret>
google:
  client_id: <client-id>
  client_secret: <secret>
```

If you do not set the credentials of a provider, its button does not show. In development and tests, the developer login is available.

### Emails / SMTP

Set the SMTP server in the credentials (see `config/configs/smtp_config.rb` for all the settings), and the sender in `mailer`:

```yml
smtp:
  address: smtp.example.com
  username: <username>
  password: <password>
mailer:
  from: advent@example.com
```

Send a test email: `bin/rails "checks:send_email[you@example.com]"`.

### LLM

The app uses LLMs for translations (Anthropic by default) and for cover images (Gemini by default). Set the API keys:

```yml
llm:
  anthropic_api_key: <key>
  gemini_api_key: <key>
```

To change the models, set `llm.translation_model` and `llm.cover_model` (any model of [RubyLLM](https://rubyllm.com)). Check them: `bin/rails "checks:llm:translate[Hello,es]"` and `bin/rails "checks:llm:cover[Hello]"`.

To give the covers your style, put reference images into `app/agents/question/cover_generator_agent/refs/`.

### Uploads and images

Uploads (avatars, covers, images in answers) go to the local disk (`storage/`) by default. To use an S3-compatible bucket (AWS S3, Cloudflare R2, and others), set the `AWS_*` variables (or `aws.*` in the credentials, see `config/configs/s3_config.rb`); check it with `bin/rails checks:s3`.

Rails resizes the images by default. The app also has a ready setup for [imgproxy](https://imgproxy.net) ([imgproxy-rails](https://github.com/imgproxy/imgproxy-rails)), off until you turn it on: in development, run `bin/imgproxy` (or `dip compose up -d imgproxy`) and restart the app. For production, see [docs/production.md](docs/production.md#optional-imgproxy-for-images).

## Content

Admins write the questions in the admin panel: a title, a rich text body, and a cover (upload it, or generate it with the "Generate cover" action). A recurring job opens the questions of each day.

The about page (`/about`) tells people what the advent is. It has a template for each UI language: `app/views/about/index.<locale>.html.erb`, and `index.html.erb` for the other languages.

## Styling / UI

- **Colors and fonts:** `app/assets/stylesheets/theme.css`. Colors use OKLCH: change a hue and a chroma, and the design tokens give all the tints for the light and dark modes.
- **Logo:** `app/views/shared/_logo.html.erb`, and the icons `public/icon.svg` and `public/icon.png`.
- **Decorations** (the page background): `app/views/layouts/_decorations.html.erb`.
- **Admin:** `config/initializers/avo.rb` ([Avo docs](https://docs.avohq.io/4.0/appearance.html)).

Read [STYLE.md](STYLE.md) before you change the templates or the styles.

## Documentation

- [docs/setup.md](docs/setup.md): turn the redprint into your app.
- [docs/production.md](docs/production.md): what you need to deploy.
- [docs/herb.md](docs/herb.md): how we use Herb and ReActionView.
- [docs/anycable.md](docs/anycable.md): how we use AnyCable.
- [STYLE.md](STYLE.md): the UI and CSS guide.
- [docs/design-system.md](docs/design-system.md): the roles of text and space, for designers.
- [AGENTS.md](AGENTS.md): the architecture and the rules for AI agents (and humans).

## Deployment

The app comes with a production Dockerfile, a [Kamal](https://kamal-deploy.org) configuration (`config/deploy.yml`), and a `Procfile` for platforms that run one (Laravel Cloud, Heroku and similar). It uses SQLite by default; a switch to PostgreSQL needs no code changes. Read [docs/production.md](docs/production.md) for the checklist.
