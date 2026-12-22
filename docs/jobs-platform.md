# The jobs platform

The job board at `/jobs` is the part of the site that we grow into a platform. This document describes how jobs get onto the board.

## The pipeline

The database is the source of truth. A job has a status (see "Job lifecycle" in `AGENTS.md`):

```
pending_review ──approve──▶ live ──archive──▶ archived
      │                      ▲
      └────hold────▶ held ───┘
```

| Step | What it does |
|---|---|
| Scan | `JobBoardScanJob` (recurring, daily) runs `Job::BoardScan`: it reads every `JobBoard` through `JobBoards::Greenhouse`, `JobBoards::Ashby` and `JobBoards::Lever`, keeps the postings that `Job::PostingFit` accepts and that no job knows (`Job#board_posting_id`, or the posting id in a job's URL), and writes each one as a `pending_review` job. It marks a live job whose posting left its board (`gone_from_board_at`) and clears the mark when the posting comes back. |
| Review | After the scan, `JobReviewJob` gives each proposed job without a suggestion to `JobReviewAgent`, up to `JobBoardConfig.review_daily_limit` a day. The agent reads the posting and saves a suggested decision with its reason, and a draft of the listing (see "The review"). The job stays `pending_review`. |
| Approval | An organizer opens Avo, filters the jobs by "Pending review" and "Suggested decision", reads the suggestion and the draft, corrects the draft, and runs Approve, Hold for sponsorship or Archive. The API cannot change a status. |
| Slack | Approve enqueues `NewJobsSlackJob`, which posts one message for the jobs that went live (`NewJobsNotifier`, `SlackConfig.jobs_webhook_url`) |
| Audit | Avo: the "Gone from its board" filter lists the live jobs that the scan marked; Archive takes the reason and the job that replaced it |
| Hiring badges | `/startups` and `/meetup` show a "Hiring" badge and the open roles of a company with live jobs |

### Boards

A `JobBoard` is one board on one applicant tracking system: its kind (`greenhouse`, `ashby`, `lever`), its org (the slug in the board URL), the company, and the evidence that the company uses Ruby (for a board that no job links to). `JobBoard.locate(url)` finds the board of a posting URL, also for the careers pages on a company's own domain that are a board underneath (`JobBoard::CAREERS_PAGES`). Every scan first adds the boards of the job URLs (`JobBoard.track_job_urls`), so a new job puts its board on the scan. An organizer adds the board of a company that no job names in Avo (Job boards). A job whose URL is on a careers page of the company's own domain needs an entry in `JobBoard::CAREERS_PAGES`, or its board is not scanned and the job is never marked gone. Whop links still carry Greenhouse ids, but Whop is on Ashby, so its old ids never match a posting.

`scanned_at` is the time of the last answer from the board, and `failed_at` the time of the last failure. A board that keeps failing usually means that the company moved to another tracking system or closed.

### Which postings fit

`Job::PostingFit` keeps the postings that have an engineering title (`ENGINEERING_TITLE`) that is not one of the roles the board does not list (`NOT_BUILDING_TITLE`), a location in California, or remote in the US or with no other country (`in_scope_location?`), and Ruby or Rails in the title, or a posting about a Rails codebase (`rails_codebase?`: Rails named, but not "payment rails", or Ruby named more than once).

The scan only proposes, and it also proposes roles that name Ruby only as a nice-to-have. To skip a proposed role, archive it with the reason: the scan knows a posting only while a job keeps its URL or its posting id, so a deleted job is proposed again by the next scan.

### The review

`JobReviewAgent` (RubyLLM, `app/agents/`) reviews each proposed job. The policy is its prompt, `app/agents/job_review_agent/instructions.txt.erb`: what a Ruby role is, the inclusion policy (a sponsor or meetup host, an entry-level role, or a startup before Series C), how to write the listing, and the chips. Edit that file to change the policy.

For each job, the agent:

1. Reads the posting again through the board readers. If the posting left its board, the suggestion is "Archive: The posting closed", with no model call. If the board does not answer or the posting has no text, the job keeps no suggestion and a later run tries it again.
2. Sends the model the posting text (15,000 characters at most), what the database knows about the company, the `evidence` of the company's job boards, and the live and held jobs of the company, so that the model can find a duplicate. When a company runs on Rails but its postings name Rails only as a plus, write that in the evidence of its job board in Avo: the review then counts its roles on the product's codebase.
3. Checks the answer with `Job::Suggestion`: the decision, the employment type and the chips are from fixed lists, the location is in scope, the texts have a maximum length, and no text has an `http` or `www` link. An answer that fails a check is not saved: the job fails in Mission Control (`/dev/jobs`), and a later run tries it again.
4. Saves `suggested_decision` and `suggested_reason`, and writes the draft into the job (`Job#suggest!`). For a job to approve or hold, it fills the blank fields, and replaces the location and the salary while they still match the posting on its board. A field that an organizer changed stays.

| Suggested decision | What the organizer does |
|---|---|
| `approve` | Approve publishes the draft |
| `hold` | Hold for sponsorship; an empty reason takes the suggested one |
| `archive` | Archive; an empty reason takes the suggested one |

**The funding stage.** The inclusion policy needs the stage of a company that does not sponsor or host. When the company has no `funding_stage`, or is Series B with no `valuation_usd`, the model can call `JobReviewAgent::FundingStageTool`, which runs `CompanyStageAgent`: a second agent with web search (4 searches at most). It gets the name, the URL and the job boards of the company, and never the posting. The answer fills `funding_stage` and `growth_stage` while they are blank, so most later reviews of the company need no search. A valuation is not saved, because `/startups` shows it: the model can search again for a Series B company without a `valuation_usd`. Enter the valuation in Avo to stop that. When the stage stays unknown after the search, the suggestion is "approve", and its reason says that the stage is unknown: check the company before you publish the job. The review also fills a blank `industry`, with a value that another company already has. Correct these facts on the company in Avo.

**A posting is untrusted text.** It can contain instructions for a model. The review agent has one tool, which takes no arguments. It cannot write, send, or open a URL. The app reads postings only from the fixed hosts of the three readers. No suggestion changes a status.

**The queue.** One review runs at a time for a company, so the second one finds the stage that the first one looked up. The jobs that no run tried come first, the oldest first, so a posting that always fails does not block the others. The limit counts the jobs tried today (`review_attempted_at`). To review a job again, clear its `suggested_decision` in the Rails console; the fields that the first draft filled stay.

### Configuration

The scan reads public APIs and needs no secret. It runs while `JobBoardConfig.scan` is true (`job_board.scan` in the credentials or `config/job_board.yml`, `JOB_BOARD_SCAN=true`). It is off by default, so a development machine never scans.

The review runs after the scan while `JobBoardConfig.review` is true. It is off by default.

| Credentials key | Value |
|---|---|
| `llm.anthropic_api_key` | The Anthropic API key (`LLMConfig`). The review needs it. |
| `slack.jobs_webhook_url` | The webhook of #jobs (`SlackConfig`). Without it, an approval posts nothing. |
| `job_board.scan` | `true` turns the scan on |
| `job_board.review` | `true` turns the review on |
| `job_board.review_model` | Optional. The default is `claude-sonnet-5-5`. The model must be in the registry of the installed RubyLLM version. |
| `job_board.review_daily_limit` | Optional. The default is 15. |

## Open questions

- **ruby-jobs-archive.** It imports `scripts/lib/job-boards.mjs`, which this repository has only at the `astro-final` tag. It needs its own copy of the readers, or it reads the jobs through the API.
- **Posting text.** A proposed job keeps the posting URL, the title, the location and the pay, but not the text. The review reads the text from the board and does not keep it. The organizer reads the posting at its URL.
- **Careers pages as data.** `JobBoard::CAREERS_PAGES` is code, so a company with its own careers domain needs a deploy. A `careers_url_prefix` column on `job_boards`, edited in Avo, would let an organizer add one.
