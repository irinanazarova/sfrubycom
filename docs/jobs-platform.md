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
| Scan | `JobBoardScanJob` (recurring, daily) runs `Job::BoardScan`: it reads every `JobBoard` through `JobBoards::Greenhouse`, `JobBoards::Ashby` and `JobBoards::Lever`, keeps the postings that `Job::PostingFit` accepts and that no job knows (`Job#board_posting_id`, or the posting id in a job's URL), and writes each one as a `pending_review` job. It marks a live job whose posting left its board (`gone_from_board_at`) and clears the mark when the posting comes back. After the scan, `Job::LinkCheck` does the same for the live jobs on other sites (see "Closed postings"). | The scan PR |
| Review | After the scan, `JobReviewJob` gives each proposed job without a suggestion to `JobReviewAgent`, up to `JobBoardConfig.review_daily_limit` a day. The agent reads the posting and saves a suggested decision with its reason, and a draft of the listing (see "The review"). The job stays `pending_review`. | The review PR |
| Approval | An organizer opens Avo, filters the jobs by "Pending review" and "Suggested decision", reads the suggestion and the draft, corrects the draft, and runs Approve, Hold or Archive. The API cannot change a status. | PR 1, the review PR |
| Slack | Approve enqueues `NewJobsSlackJob`, which posts one message for the jobs that went live (`NewJobsNotifier`, `SlackConfig.jobs_webhook_url`) | PR 2 |
| Audit | A live job whose posting is gone leaves `/jobs` by itself. Avo: the "Posting gone, hidden from /jobs" filter lists these jobs; Archive takes the reason and the job that replaced it | The scan PR |
| Hiring badges | `/startups` and `/meetup` show a "Hiring" badge and the open roles of a company with listed jobs (`Job.listed`) | PR 3 |

### Boards

A `JobBoard` is one board on one applicant tracking system: its kind (`greenhouse`, `ashby`, `lever`), its org (the slug in the board URL), the company, and the evidence that the company uses Ruby (for a board that no job links to). `JobBoard.locate(url)` finds the board of a posting URL, also for the careers pages on a company's own domain that are a board underneath (`JobBoard::CAREERS_PAGES`, the `OWN_DOMAIN` list of the Astro script). Every scan first adds the boards of the job URLs (`JobBoard.track_job_urls`), so a new job puts its board on the scan. `Astro::JobWatchlistImport` writes the boards of `job-watchlist.js`. After cutover, an organizer adds a board in Avo (Job boards). A job whose URL is on a careers page of the company's own domain needs an entry in `JobBoard::CAREERS_PAGES`, or its board is not scanned, and only a 404 or 410 from its link marks the job gone. Whop links still carry Greenhouse ids, but Whop is on Ashby, so its old ids never match a posting.

`scanned_at` is the time of the last answer from the board, and `failed_at` the time of the last failure. A board that keeps failing usually means that the company moved to another tracking system or closed.

### Closed postings

A live job whose posting is gone leaves `/jobs`, the "Hiring" badges and the job counts at once (`Job.listed`), and returns when the posting does. The scan marks the jobs on the boards that it reads. `Job::LinkCheck` marks the others: a link that answers 404 or 410 is gone. A board whose API answers 404 or 410 is gone with all its postings. No other failure hides a job. Some sites do not tell that a role closed: they answer 200 (SerpApi, Notion), redirect to another page (GitHub, Omnissa) or refuse the request. Check these by hand. In Avo, the "Posting gone, hidden from /jobs" filter lists the marked jobs, to archive them.

### Which postings fit

`Job::PostingFit` keeps the classifiers of `job-boards.mjs`, with their reasons: an engineering title (`ENGINEERING_TITLE`) that is not one of the roles the board does not list (`NOT_BUILDING_TITLE`), a location in California, or remote in the US or with no other country (`in_scope_location?`), and Ruby or Rails in the title, or a posting about a Rails codebase (`rails_codebase?`: Rails named, but not "payment rails", or Ruby named more than once).

The scan only proposes, and it also proposes roles that name Ruby only as a nice-to-have. To skip a proposed role, archive it with the reason: the scan knows a posting only while a job keeps its URL or its posting id, so a deleted job is proposed again by the next scan.

### The review

`JobReviewAgent` (RubyLLM, `app/agents/`) does what the model step of the Astro workflow did. The policy is its prompt, `app/agents/job_review_agent/instructions.txt.erb`: what a Ruby role is, which places are in scope, how to write the listing, and the chips. Edit that file to change the policy.

For each job, the agent:

1. Reads the posting again through the board readers. If the posting left its board, the suggestion is "Archive: The posting closed", with no model call. If the board does not answer (a 404 is an answer: the board closed) or the posting has no text, the job keeps no suggestion and a later run tries it again.
2. Sends the model the posting text (15,000 characters at most), what the database knows about the company, the `evidence` of the company's job boards, and the live and held jobs of the company, so that the model can find a duplicate. When a company runs on Rails but its postings name Rails only as a plus, write that in the evidence of its job board in Avo: the review then counts its roles on the product's codebase.
3. Checks the answer with `Job::Suggestion`: the decision, the employment type and the chips are from fixed lists, the location is in scope, the texts have a maximum length, and no text has an `http` or `www` link. An answer that fails a check is not saved: the job fails in Mission Control (`/dev/jobs`), and a later run tries it again.
4. Saves `suggested_decision` and `suggested_reason`, and writes the draft into the job (`Job#suggest!`). For a job to approve, it fills the blank fields, and replaces the location and the salary while they still match the posting on its board. A field that an organizer changed stays.

| Astro | Suggested decision | What the organizer does |
|---|---|---|
| ADD | `approve` | Approve publishes the draft |
| HOLD | none | Only a person holds a job, with a reason |
| SKIP | `archive` | Archive; an empty reason takes the suggested one |

**The funding stage.** The board lists a Ruby role of any company in California or remote in the US, whatever its stage. The stage only shows on the job card and in the stage filter. When the company has no `growth_stage`, the model can call `JobReviewAgent::FundingStageTool`, which runs `CompanyStageAgent`: a second agent with web search (4 searches at most). It gets the name, the URL and the job boards of the company, and never the posting. The answer fills `funding_stage` and `growth_stage` while they are blank. The review also fills a blank `industry`, with a value that another company already has. Correct these facts on the company in Avo.

**A posting is untrusted text.** It can contain instructions for a model. The review agent has one tool, which takes no arguments. It cannot write, send, or open a URL. The app reads postings only from the fixed hosts of the three readers. No suggestion changes a status.

**The queue.** One review runs at a time for a company, so the second one finds the stage that the first one looked up. The jobs that no run tried come first, the oldest first, so a posting that always fails does not block the others. The limit counts the jobs tried today (`review_attempted_at`). To review a job again, clear its `suggested_decision` in the Rails console; the fields that the first draft filled stay.

### Configuration

The scan reads public APIs and needs no secret. It runs while `JobBoardConfig.scan` is true (`job_board.scan` in the credentials or `config/job_board.yml`, `JOB_BOARD_SCAN=true`). It is off by default, so a development machine never scans.

The review runs after the scan while `JobBoardConfig.review` is true. It is off by default.

| Credentials key | Value |
|---|---|
| `llm.anthropic_api_key` | The Anthropic API key (`LLMConfig`). The review needs it. |
| `job_board.scan` | `true` turns the scan on |
| `job_board.review` | `true` turns the review on |
| `job_board.review_model` | Optional. The default is `claude-sonnet-5-5`, the model of the Astro workflow. The model must be in the registry of the installed RubyLLM version. |
| `job_board.review_daily_limit` | Optional. The default is 15, as in the Astro workflow. |

## The order of the move

1. Merge the stacked PRs: the lifecycle, Slack, the hiring badges, the scan, the review.
2. Deploy. Run `bin/rails astro:import:jobs` and `bin/rails astro:import:job_watchlist` once more against the latest Astro checkout, so the database has the last listings and boards. On Fly, the image has no `src/data`: run the imports where a checkout of the Astro repository is (for example, against a copy of the production database), or copy the two files to the machine and set `ASTRO_ROOT`.
3. Add `slack.jobs_webhook_url` to the production credentials. Add `llm.anthropic_api_key`. Set `job_board.scan: true` and `job_board.review: true`.
4. In the Astro repository, turn off `scan-job-boards.yml` and `jobs-to-slack.yml`, or a commit there and an approval here post the same job twice and propose the same candidate twice. Close the "job-candidates" issue.
5. From then on, Avo is where jobs change. `Astro::JobsImport` deletes the jobs that left `jobs.js` (it keeps the ones in review), so do not run it after the first scan in Rails: remove `astro:import:jobs`, `astro:import:job_watchlist`, `Astro::JobsImport`, `Astro::JobComments` and `Astro::JobWatchlistImport` together with `AstroConfig`.

## Open questions

- **ruby-jobs-archive.** It imports `scripts/lib/job-boards.mjs` from the Astro repository. When the Astro repository is archived, it needs its own copy of the readers, or it reads the scan results of the Rails app through the API.
- **Posting text.** A proposed job keeps the posting URL, the title, the location and the pay, but not the text. The review reads the text from the board and does not keep it. The organizer reads the posting at its URL.
- **Careers pages as data.** `JobBoard::CAREERS_PAGES` is code, so a company with its own careers domain needs a deploy. A `careers_url_prefix` column on `job_boards`, edited in Avo, would let an organizer add one.
- **Skipped candidates.** The Astro review skipped some candidates and kept that only in the "job-candidates" issue. The first scan in Rails proposes them again (50 proposals in a dry run on December 21, 2026); archive the ones to skip, and the scan does not propose them again.
- **Prose ids.** Some archived roles in `jobs.js` are a Greenhouse id in prose without a URL. The scan in Rails does not know them, so it can propose such a role once more if it is still open.
