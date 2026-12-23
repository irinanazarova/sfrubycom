# SF Ruby

**SF Ruby is the community of Ruby developers and founders in San Francisco.** We meet every month at a Ruby company in the city, run the San Francisco Ruby Conference every year, and keep a job board of Ruby and Rails roles in California and remote in the US. Everyone is welcome: people who write Ruby every day, people who are learning it, and people who want to know who builds with Ruby here.

This repository is the code of [sfruby.com](https://sfruby.com).

![Ruby startups of the Bay Area on a pixel sky, the /startups page of sfruby.com](docs/images/startups.webp)

## Come to the conference

**The San Francisco Ruby Conference 2027 is on September 9, 2027, at SFJAZZ in San Francisco.** It is the third year of the conference, organized by [Evil Martians](https://evilmartians.com) and SF Ruby: talks by people who build products with Ruby, startup demos, and the companies that hire Ruby engineers, in one room.

- [Tickets on Luma](https://luma.com/sfrubyconf2027)
- [The scholarship program](https://sfruby.com/scholarship): a free ticket for students learning Ruby, recent grads, career changers and self-taught developers
- [The code of conduct](https://sfruby.com/cc)
- The past years: [2026 at SFJAZZ](https://sfruby.com/2026) (November 10–12) and [2025 at Fort Mason](https://sfruby.com/schedule-2025) (November 19–21), with [the talks on video](https://sfruby.com/videos) and [the photos](https://sfruby.com/photos)

## Give a talk

- **At the conference:** send a proposal through the [call for proposals](https://cfp.sfruby.com).
- **At a meetup:** tell the community about something you built with Ruby. [Propose a meetup talk](https://forms.gle/EZLqENWd5VjiLduq8).
- **A startup demo:** show your product to the community in a few minutes. [Apply for a demo slot](https://docs.google.com/forms/d/e/1FAIpQLSdTg1VZIMOyWqffBZgsQxxWbSWYOKmp_kFVnQhtJvlgvdabyw/viewform).

## Come to a meetup

The SF Ruby meetup is free, once a month, at a Ruby company in San Francisco: talks, demos, food, and people who build with Ruby. [The meetup page](https://sfruby.com/meetup) shows the next meetup, the recordings of the last ones and the companies that hosted us. Register for each meetup on [Luma](https://lu.ma/sfruby).

Your company can host one: [read what hosting takes](https://sfruby.com/host).

## Talk to the community

- [Join the SF Ruby Slack](https://sfruby.com/slack): ask questions, share what you built, find a co-founder or a job.
- [Read the blog](https://sfruby.com/blog).
- Follow SF Ruby on [X](https://x.com/sfrubyconf), [Bluesky](https://bsky.app/profile/sfruby.com) and [LinkedIn](https://www.linkedin.com/company/sfrubyconf/).

## Find a Ruby job, or hire

[The job board](https://sfruby.com/jobs) lists open Ruby and Rails roles at any company, in California or remote in the US. The roles of conference sponsors and recent hosts come first, then the entry-level ones. Filter by remote or on-site, by level, by salary and by stack. Recruiters publish the roles of their own company. An organizer reads every role that the daily scan finds, and the approved ones go to the #jobs channel of the Slack.

To list a role at your company, open the board and choose "Post a Job" for the rules.

## Meet the Ruby startups of San Francisco

[The startups page](https://sfruby.com/startups) lists the companies that build their product with Ruby and spoke, demoed or gave an interview at SF Ruby, with their funding and their open roles. [The videos](https://sfruby.com/videos) have their demos and the founder interviews.

## Sponsor

Sponsors meet the Ruby engineers of San Francisco at the conference and through the year, and post their roles on the job board.

- [The 2027 packages](https://sfruby.com/sponsor-2027)
- [The 2027 prospectus (PDF)](https://sfruby.com/sfruby-2027-prospectus.pdf)
- Questions: [irina@evilmartians.com](mailto:irina@evilmartians.com)

For anything else, write to [conference@sfruby.com](mailto:conference@sfruby.com) or see [the contact page](https://sfruby.com/contact).

---

## How sfruby.com is built

sfruby.com is a Rails app, and it shows how we build Rails apps at [Evil Martians](https://evilmartians.com). Each company, person, event and talk is one database record: a company that hosts meetups, gives talks, sponsors the conference and posts jobs is one row with one logo. Organizers edit the records in an admin panel, the meetups sync from Luma every hour, and the job board finds new roles every morning.

### The foundation

- **[Ruby 4.0](https://www.ruby-lang.org) and edge [Rails 8.2](https://rubyonrails.org).**
- **[SQLite](https://sqlite.org) for the data and for the jobs queue** ([Solid Queue](https://github.com/rails/solid_queue), inside the Puma process). [Litestream](https://litestream.io) copies the database to S3 within seconds of each change, and a nightly job copies the uploads ([docs/backups.md](docs/backups.md)).
- **One machine on [Fly.io](https://fly.io),** with [Thruster](https://github.com/basecamp/thruster) in front of Puma. The repository also has a [Kamal](https://kamal-deploy.org) configuration.

### The views

- **[Herb](https://herb-tools.dev) and [ReActionView](https://reactionview.dev): HTML-aware ERB.** Templates use component tags (`<Shared.PageHero title="Jobs" />`), styles scoped to their template, and strict locals in every partial. `herb-lint`, with our own rules in `.herb/rules/`, checks every template.
- **No JavaScript build and no frontend framework.** [Turbo](https://turbo.hotwired.dev) morphs the page when a filter changes, so the scroll position and an open sheet stay. Sheets and dialogs are the native `<dialog>` with HTML invoker commands, and a few small scripts in `app/javascript/behaviors` do the rest. [Import maps](https://github.com/rails/importmap-rails) and [Propshaft](https://github.com/rails/propshaft) serve them.
- **Plain CSS in cascade layers,** with OKLCH colors and design tokens named for their role (`--gap-inline`, `--padding-card`). [Lightning CSS](https://lightningcss.dev) compiles it. [STYLE.md](STYLE.md) and [docs/design-system.md](docs/design-system.md) describe the 8-bit design system.
- **[Lookbook](https://lookbook.build) previews the partials and every token,** and a spec checks that each token and text class is documented.

### The data and the admin

- **[Avo 4](https://avohq.io) is the admin panel.** Organizers approve, hold and archive jobs there with one action, and fix any record. [Mission Control](https://github.com/rails/mission_control-jobs) shows the background jobs.
- **[Anyway Config](https://github.com/palkan/anyway_config) types every setting.** Each integration has a config class in `config/configs/`, and the secrets are in the Rails credentials.
- **The job board reads the public APIs of Greenhouse, Ashby and Lever** every morning, proposes each new Ruby role, and marks a live role whose posting closed.
- **[RubyLLM](https://rubyllm.com) reviews each proposed role.** An agent reads the posting and suggests approve, hold or archive, with a reason and a draft listing. A second agent searches the web for the company's funding stage. The posting is untrusted text, so the review agent has no tool that writes, sends or opens a URL, and a person makes every decision. [docs/jobs-platform.md](docs/jobs-platform.md) describes the pipeline.

### Agents read and edit the site

- **Each page has a Markdown version for AI agents:** `/jobs.md`, or `/jobs` with `Accept: text/markdown`. [/llms.txt](https://sfruby.com/llms.txt) lists them, and [/llms-full.txt](https://sfruby.com/llms-full.txt) joins them.
- **Organizers' agents edit the data through a JSON API** and the `bin/sfruby` command-line client. Each write records a revision with the token that made it, and only a person can put a job on the board.

### The architecture and the checks

- **Layered architecture,** as in *Layered Design for Ruby on Rails Applications* by Vladimir Dementyev: presentation, application, domain and infrastructure, and a lower layer never calls a higher one. [Archspec](https://archspecrb.dev) checks the layers on every push (`Archspec.rb`).
- **No comments in the code.** Names, constants, validations and specs carry the meaning, and three checks enforce the rule.
- **[RSpec](https://rspec.info) with [TestProf](https://test-prof.evilmartians.io)** (`let_it_be`), [n_plus_one_control](https://github.com/palkan/n_plus_one_control) on every page with a list, and system specs in headless Chrome with [Cuprite](https://github.com/rubycdp/cuprite). [ruby_llm-test](https://github.com/RockSolt/ruby_llm-test) stubs the model, so the specs never call it.
- **[Standard](https://github.com/standardrb/standard) via RuboCop, [Brakeman](https://brakemanscanner.org) and [bundler-audit](https://github.com/rubysec/bundler-audit),** run by [Lefthook](https://github.com/evilmartians/lefthook) before each commit and push, and by CI on every pull request.
- **AI coding agents follow the same rules.** [AGENTS.md](AGENTS.md) has the architecture and the conventions, and [rails-hyperdrive](https://github.com/rails-hyperdrive/rails-hyperdrive) with [layered-rails-skills](https://github.com/palkan/layered-rails-skills) gives agents the layered design skills and a reviewer.

## Contributing

Found a typo or a bug on sfruby.com? [Open an issue](https://github.com/irinanazarova/sfrubycom/issues) or a pull request.

To run the site on your machine:

1. Install Ruby 4.0, SQLite 3 and libvips (`brew install vips` on macOS). Bun comes with the gems.
2. Clone the repository and set it up:

   ```sh
   git clone git@github.com:irinanazarova/sfrubycom.git
   cd sfrubycom
   bin/setup
   ```

3. Run `bin/dev` and open [localhost:3000](http://localhost:3000). To open the admin panel at `/admin`, sign in with "Developer Login" as `admin@example.com`.

Run the specs with `bundle exec rspec`. [AGENTS.md](AGENTS.md) has the architecture, the commands and the rules, and [STYLE.md](STYLE.md) the UI guide.

Until December 2026, this repository held the Astro version of the site. Its last commit is the [`astro-final`](https://github.com/irinanazarova/sfrubycom/tree/astro-final) tag.

## License

[MIT](LICENSE). Built by [Evil Martians](https://evilmartians.com) for the SF Ruby community, from the [redprints-advent](https://github.com/evilmartians/redprints-advent) template.
