# Make the redprint your app

This guide turns the redprint into your advent calendar. It takes about an hour, without the design work.

> [!TIP]
> With Claude Code, run the `advent-setup` skill: it asks you questions and does these steps with you.

## 1. Get the code

1. Copy the repository (do not fork it, if you want a private app) and run `bin/setup`.
2. Run `bin/dev` and open [localhost:3000](http://localhost:3000). Sign in as `carol@example.com` (an admin) with "Developer Login".
3. Look around: the calendar, a question page, the profile, the admin panel (`/admin`).

## 2. Global settings

Edit `config/app.yml` (all the settings have comments there):

- `app_name`: the name in the header, the page titles, and the emails.
- `time_zone`: the zone where questions open at midnight.
- `advent_days`: 24 or 31.
- `advent_year`: leave it empty for the current year.
- `content_locales`: the languages that people can translate content into.
- `oauth_registration`: who can create an account with GitHub or Google (`open`, `domains`, or `closed`).
- In `production:`, set `host` to your domain.

Set the UI languages in `config/application.rb`:

```ruby
config.i18n.available_locales = %i[en ru es]
config.i18n.default_locale = :en
```

To add a UI language, copy `config/locales/en.yml` to `<locale>.yml` and translate it. To remove one, remove it from `available_locales` and delete its file.

## 3. Texts

- **The about page:** `app/views/about/index.<locale>.html.erb` for each UI language, and `index.html.erb` for the other languages. Tell people what your advent is and how it works.
- **The sign-in page:** the short intro is in the locale files (`auth.sessions.new.about_text`).
- **Emails:** the templates are in `app/views/mailers/`, the styles in `app/views/mailers/email.css` (read `email.css.spec.md` there first).

## 4. Design

- **Colors, fonts, and corners:** `app/assets/stylesheets/theme.css`, the only file to change for a new brand: the hues (pick them at [oklch.com](https://oklch.com)), the brand color and the page background for the light and the dark mode, the fonts (it has an example for a self-hosted font), and the corner radius.
- **Logo:** `app/views/shared/_logo.html.erb`, and the icon `public/icon.svg` from the logo mark.
- **Decorations:** `app/views/layouts/_decorations.html.erb` (the page background). Replace it or remove it.
- **Emails, the admin panel, `public/icon.png`:** they cannot read the theme and keep copies of its values: `app/views/mailers/email.css` (follow `email.css.spec.md`; `bin/bun herb-lint` checks the values), the accent colors in `config/initializers/avo.rb`, and `icon.png` (512×512, rendered from `icon.svg`).

Check your changes in Lookbook ([localhost:3000/dev/lookbook](http://localhost:3000/dev/lookbook)): the "theme" option switches light and dark mode, the "viewport" option shows a phone screen. Read [STYLE.md](../STYLE.md) before you change templates.

## 5. Services

Put the secrets into Rails credentials (`bin/rails credentials:edit`) or into env variables. See the [README](../README.md#setting-up) for the keys.

| Service | What for | Required |
|---|---|---|
| GitHub and/or Google OAuth | Sign-in | No: magic links and invitations work without them |
| SMTP | Magic links, invitations, notifications | Yes, in production |
| Anthropic (or another LLM) | Translations | No: without it, the "Translate" button shows an error |
| Gemini (or another image model) | Cover images | No: you can upload covers |

For covers in your style, put 1–3 reference images into `app/agents/question/cover_generator_agent/refs/`.

## 6. Questions

1. Sign in as an admin and open `/admin`.
2. Add a question for each day: a title, a body, a cover.
3. Optionally, translate the questions (the "Translate" action) into the content languages.

## 7. Check

```sh
bundle exec rspec
bundle exec rspec spec/system
bin/rails lookbook:spec
```

Then deploy: read [production.md](production.md).
