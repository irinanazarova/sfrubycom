# The jobs platform

The job board at `/jobs` is the part of the site that we grow into a platform. This document describes how jobs get onto the board today, on the Astro site, and how the same work runs in the Rails app. It also gives the order in which each part moves, and what turns off in the Astro repository at cutover.

## The pipeline on the Astro site

On the Astro site, `src/data/jobs.js` is the database. Everything that changes the board is a commit to that file.

| Step | Where | What it does |
|---|---|---|
| Scan | `.github/workflows/scan-job-boards.yml` (daily, 14:23 UTC), `scripts/scan-job-boards.mjs`, `scripts/lib/job-boards.mjs` | Reads every Greenhouse, Ashby and Lever board that `jobs.js` links to (live, held or archived listings) and every board in `src/data/job-watchlist.js`. Keeps the engineering roles in California or US-remote that name Ruby or Rails and whose posting id `jobs.js` does not mention. Adds them as a checklist to the "job-candidates" GitHub issue. |
| Review | The same workflow, `scripts/job-review.mjs` | Gives 15 candidates a day, with the posting text, to a model with no shell. The model decides ADD, HOLD or SKIP for each, writes the listing into `jobs.js` and `src/utils/jobFacets.js`, and the workflow opens a "jobs-review" pull request. |
| Approval | A person merges the pull request | The listing is on `/jobs` after the deploy. |
| Slack | `.github/workflows/jobs-to-slack.yml`, `scripts/post-new-jobs.mjs` | Diffs the job ids of `jobs.js` between two commits, waits for the deploy, and posts the new jobs to #jobs through the `SLACK_JOBS_WEBHOOK` secret. |
| Audit | By hand, about monthly | Moves closed listings into the commented ARCHIVED block of `jobs.js`, with the reason. Roles that wait for a sponsorship go into the commented PENDING SPONSORSHIP block. |

`scripts/lib/job-boards.mjs` has a second user: the private `ruby-jobs-archive` repository checks out the Astro repository and imports the board readers and the classifiers to record every Ruby posting on these boards.

## The pipeline in the Rails app

The database is the source of truth. A job has a status (see "Job lifecycle" in `AGENTS.md`):

```
pending_review ──approve──▶ live ──archive──▶ archived
      │                      ▲
      └────hold────▶ held ───┘
```

| Step | Rails | Status |
|---|---|---|
| Scan | `JobBoardScanJob` (recurring, daily) runs `Job::BoardScan`: it reads every `JobBoard` through `JobBoards::Greenhouse`, `JobBoards::Ashby` and `JobBoards::Lever`, keeps the postings that `Job::PostingFit` accepts and that no job knows (`Job#board_posting_id`, or the posting id in a job's URL), and writes each one as a `pending_review` job. It marks a live job whose posting left its board (`gone_from_board_at`) and clears the mark when the posting comes back. | This PR |
| Review | An organizer opens Avo, filters the jobs by "Pending review", reads the posting at its URL, writes the description and the chips, and runs Approve, Hold for sponsorship or Archive. An agent can do the writing part through `bin/sfruby update jobs <slug> ...`; the API cannot change a status. | PR 1 |
| Approval | The Avo Approve action | PR 1 |
| Slack | Approve enqueues `NewJobsSlackJob`, which posts one message for the jobs that went live (`NewJobsNotifier`, `SlackConfig.jobs_webhook_url`) | PR 2 |
| Audit | Avo: the "Gone from its board" filter lists the live jobs that the scan marked; Archive takes the reason and the job that replaced it | This PR |
| Hiring badges | `/startups` and `/meetup` show a "Hiring" badge and the open roles of a company with live jobs | PR 3 |

### Boards

A `JobBoard` is one board on one applicant tracking system: its kind (`greenhouse`, `ashby`, `lever`), its org (the slug in the board URL), the company, and the evidence that the company uses Ruby (for a board that no job links to). `JobBoard.locate(url)` finds the board of a posting URL, also for the careers pages on a company's own domain that are a board underneath (`JobBoard::CAREERS_PAGES`, the `OWN_DOMAIN` list of the Astro script). Every scan first adds the boards of the job URLs (`JobBoard.track_job_urls`), so a new job puts its board on the scan. `Astro::JobWatchlistImport` writes the boards of `job-watchlist.js`. After cutover, an organizer adds a board in Avo (Job boards). A job whose URL is on a careers page of the company's own domain needs an entry in `JobBoard::CAREERS_PAGES`, or its board is not scanned and the job is never marked gone. Whop links still carry Greenhouse ids, but Whop is on Ashby, so its old ids never match a posting.

`scanned_at` is the time of the last answer from the board, and `failed_at` the time of the last failure. A board that keeps failing usually means that the company moved to another tracking system or closed.

### Which postings fit

`Job::PostingFit` keeps the classifiers of `job-boards.mjs`, with their reasons: an engineering title (`ENGINEERING_TITLE`) that is not one of the roles the board does not list (`NOT_BUILDING_TITLE`), a location in California, or remote in the US or with no other country (`in_scope_location?`), and Ruby or Rails in the title, or a posting about a Rails codebase (`rails_codebase?`: Rails named, but not "payment rails", or Ruby named more than once).

The scan only proposes, and it also proposes roles that name Ruby only as a nice-to-have. To skip a proposed role, archive it with the reason: the scan knows a posting only while a job keeps its URL or its posting id, so a deleted job is proposed again by the next scan. The inclusion policy (a sponsor or meetup host, an entry-level role, or a startup before Series C), the description and the chips need a person.

### Configuration

The scan reads public APIs and needs no secret. It runs while `JobBoardConfig.scan` is true (`job_board.scan` in the credentials or `config/job_board.yml`, `JOB_BOARD_SCAN=true`). It is off by default, so a development machine never scans.

## The order of the move

1. Merge the stacked PRs: the lifecycle, Slack, the hiring badges, the scan.
2. Deploy. Run `bin/rails astro:import:jobs` and `bin/rails astro:import:job_watchlist` once more against the latest Astro checkout, so the database has the last listings and boards. On Fly, the image has no `src/data`: run the imports where a checkout of the Astro repository is (for example, against a copy of the production database), or copy the two files to the machine and set `ASTRO_ROOT`.
3. Add `slack.jobs_webhook_url` to the production credentials. Set `job_board.scan: true`.
4. In the Astro repository, turn off `scan-job-boards.yml` and `jobs-to-slack.yml`, or a commit there and an approval here post the same job twice and propose the same candidate twice. Close the "job-candidates" issue.
5. From then on, Avo is where jobs change. `Astro::JobsImport` deletes the jobs that left `jobs.js` (it keeps the ones in review), so do not run it after the first scan in Rails: remove `astro:import:jobs`, `astro:import:job_watchlist`, `Astro::JobsImport`, `Astro::JobComments` and `Astro::JobWatchlistImport` together with `AstroConfig`.

## Open questions

- **The review step.** The Astro workflow had a model write the listing (the description, the chips, the facets). In Rails, the organizer writes it in Avo, or an agent writes it through `bin/sfruby`. A recurring agent in the app (`app/agents`) could do it once its prompt and its limits are agreed.
- **ruby-jobs-archive.** It imports `scripts/lib/job-boards.mjs` from the Astro repository. When the Astro repository is archived, it needs its own copy of the readers, or it reads the scan results of the Rails app through the API.
- **Posting text.** A proposed job keeps the posting URL, the title, the location and the pay, but not the text. The reviewer reads the posting at its URL.
- **Careers pages as data.** `JobBoard::CAREERS_PAGES` is code, so a company with its own careers domain needs a deploy. A `careers_url_prefix` column on `job_boards`, edited in Avo, would let an organizer add one.
- **Skipped candidates.** The Astro review skipped some candidates and kept that only in the "job-candidates" issue. The first scan in Rails proposes them again (50 proposals in a dry run on December 21, 2026); archive the ones to skip, and the scan does not propose them again.
- **Prose ids.** Some archived roles in `jobs.js` are a Greenhouse id in prose without a URL. The scan in Rails does not know them, so it can propose such a role once more if it is still open.
