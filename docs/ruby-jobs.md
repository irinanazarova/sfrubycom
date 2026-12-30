# Ruby Jobs: accounts, profiles and introductions

The job board (docs/jobs-platform.md) lists roles. This part connects people. Engineers get a profile with their SF Ruby history, tools for the job search, and introductions to companies. Recruiters get a cabinet: the candidates who asked for an introduction, and the jobs of their company. The product collects its own events and feedback.

## Rules

1. **Attendance is confirmed.** A person attended an event when they were checked in on Luma, were one of its hosts on Luma, or gave a talk there. A registration does not count, and nobody reports attendance by hand.
2. **Private by default.** A profile is public, and shows attendance, only after its owner turns each on. Saved jobs, applications and alerts are never public.
3. **A person starts each share.** A recruiter sees a person only after that person asks for an introduction to a job of the recruiter's company. There is no search of people, no score and no ranking.
4. **We keep no contact data of people who did not sign up.** A check-in or a hosting has a keyed digest of the email, with no name and no email.
5. **An emailed link never writes on GET.** Mail scanners open links. The link renders a page, and a button on the page writes. A link that signs a person in is the exception: it gives access only to the browser that opens it.
6. **Anyone can join.** A new account is an engineer. A recruiter still needs an invitation. `AppConfig.registration` closes sign-up, or limits it to some mail domains.
7. **A recruiter's job requires Ruby, or strongly prefers it.** The form asks which.

## Records

| Record | Holds | Notes |
|---|---|---|
| `User` (exists) | name, email, admin, audience | The audience is `engineer` or `recruiter`, from the invitation |
| `User::Profile` | handle, headline, location, bio, links, `published`, `shows_attendance` | One per user. The handle is the GitHub login. A profile without a handle cannot be public |
| `User::Email` | an extra address, `confirmed_at` | A confirmed address belongs to one user, `users.email` included. An unconfirmed one reserves nothing |
| `Invitation` | code, name, audience, person, expected GitHub login, `expires_at`, `revoked_at`, `accepted_at`, user | An organizer makes it in Avo and sends the link by hand. An invitation that names a person needs the expected login |
| `CheckIn` | event or conference, email digest, time | Written by the import only |
| `Hosting` | event or conference, email digest | A host of the event page on Luma. Written by the import only |
| `Person#user` | the account of a speaker | One user can have several `Person` rows, because a person is a record per spelling of the name |
| `JobMark` | user, job, kind (`saved`, `applied`) | Private. One per user, job and kind |
| `JobAlert` | user, `board_query`, `covered_until` | The query is the normalized params of `Job::Board`, so the same filters are one alert |
| `Introduction` | user, company, job, job title, note, contact address, `shares_attendance`, status, stage, `outcome_requested_at`, `reported_outcome` | The company and the title are copies: the introduction stays with its company when the job changes or goes |
| `Company::Domain` | company, domain | An organizer adds it in Avo. Public mail domains are refused |
| `Recruiter` | user, company, `removed_at`, summary frequency, `covered_until` | One per user. The work address is a query: the confirmed address of the user on a domain of the company. Mail goes there |
| `Introduction::StageChange` | introduction, stage, user, time | Written by `Introduction#review` |
| `ProductEvent` | name, user, audience, subject, time | Only actions that leave no other record |
| `Feedback`, `FeedbackTheme` | message, kind, question, page, `read_at`; the theme has the title and the status | |

New columns: `jobs.tracking_query`, `jobs.live_at`, `jobs.ruby_requirement`, `conferences.luma_id`, `check_ins_attempted_at` and `check_ins_imported_at` on events and conferences, `people.user_id`, `revisions.user_id` and `revisions.author_name`, `users.feedback_requested_at`.

## Where the code goes

| Layer | Code |
|---|---|
| Presentation | `ProfilesController` (public page), `My::` controllers (profile, emails, jobs, alerts, introductions, account), `Recruiting::` controllers (candidates, jobs, settings), `ProductReviewsController` (organizers), Avo resources and actions |
| Application | Forms for writes that touch more than one record, policies, jobs, mailers |
| Domain | The records above, `CheckIn::LumaImport`, `Attendable` (what events and conferences share for check-ins and hostings), `EmailMatchable` (the keyed digest that both keep), `Job#apply_url`, `ProductReview` (the funnel, a query object) |
| Infrastructure | `Luma::Client#guests`, `Luma::Client#hosts` |

- The `My::` controllers find records through their owner (`current_user.job_alerts.find(...)`). The `Recruiting::` controllers find them through the policies in `app/policies/recruiting/`: `Recruiting::IntroductionPolicy` gives the introductions in the cabinet of the recruiter's company, `Recruiting::JobPolicy` its live jobs. A recruiter who was removed gets nothing from them. An action of a `Recruiting::BaseController` that asks no policy raises. The summary email is sent from a job, so it uses no policy: it reads `Recruiter#candidates`.
- `User::ProfilePolicy` gives the public profiles and the user's own profile. The candidate page also shows a profile that is not public: the person sent it to the company with the request.
- Models get plain values. They do not read the session or the current user.
- A model sends no email. A form, an Avo action or a job does, and only when the model reports that its state changed.
- A change of status is a method of the model that locks the row, checks the current status, and returns false when there is nothing to change. So a double click sends one email.

## Flows

**Sign up.** Anyone joins on `/auth/sign_in`, with GitHub or with an email address. An address without an account gets a link to a page that asks for the name; the button on that page creates the account (`Auth::RegistrationToken`). The page says the same for every address, so it does not tell who has an account. `return_to` takes the person back to the page they came from. `EmailLimited` caps the emails that a stranger can make us send: per visitor, per address (a "+tag" does not make a new one) and for the whole site. The cap for the site protects our mail reputation, and an attacker can use it to stop sign-in by email for an hour; GitHub sign-in still works. A person who joined by email connects GitHub on `/my/profile` (`Auth::ConnectionForm`), which also uses an invitation that they opened before. `/join/:code` keeps the code in the session and shows the GitHub button and, for a recruiter, a registration by email. The user keeps the audience of the invitation. `Auth::OAuthForm` signs in a known account, or makes one when registration is open or the code is good. The rules live in the models: `Invitation#accept!` takes a code once, under a lock, and links the person. When the GitHub login is not the expected one, it refuses, makes no account, and leaves the code unused; `User::Profile.claim_handle!` follows the GitHub login at each sign-in. GitHub gives a released login to a new owner, so the profile that held the handle before loses it and stops being public. A public profile has `noindex`, so search engines do not list people. A known account can accept a code too. Every form that signs in or registers finds the user with `User.with_confirmed_address(email)`, so an extra address and a new account cannot share an address.

**Speakers.** Talks show on the profile of the user that a `Person` links to. Only an accepted invitation or an organizer makes this link. The GitHub login in a speaker's links is a hint for the organizer in Avo, because an old login can have a new owner.

**Attendance.** `CheckInsImportJob` runs every hour and takes a few ended gatherings, the least recently attempted first: the ones never imported, and the ones that ended in the last week, each at most once a day. `CheckIn::LumaImport` reads all pages and the hosts first, then replaces the check-ins and the hostings of the gathering in one transaction. An answer with no check-ins, or with no hosts, does not replace the ones that we have. When Luma answers 429, the run stops and the next hour goes on. The attendance of a user (`User#attended_gatherings`) is a query: the check-ins and the hostings with a digest of one of the user's confirmed addresses, and the gatherings of the user's talks that are over. So a new address, a late check-in, or a new link from a `Person` to the user needs no other step. A host counts without a check-in, also one who only helps to run the event on Luma. A guest counts when a ticket of that guest is checked in. `Event::LumaSync` writes `conferences.luma_id`, since the conferences have Luma pages of their own.

**An extra address.** The person adds an address and gets a link to it. The link opens a page with a "Confirm" button, which works only in the session of the user who added the address.

**Job tools.** A signed-in person saves a job or marks it as applied on `/jobs`. An alert keeps the filters of the page. Each morning one job per alert locks it, takes the listed jobs whose `live_at` is between `covered_until` and now, filters them with `Job::Board`, moves `covered_until`, and sends the email when there are jobs. A new alert starts at its creation. `live_at` changes only when a job turns live. So a job that is gone from its board on the morning after it turned live, and comes back later, is in no alert.

**Introductions.** The person writes a line on a job, chooses one of their confirmed addresses for the company, chooses whether to share the number of events, reads what the company will get, and sends it. The address must still be confirmed on the day the introduction goes out.

```
requested ──pass on──▶ passed_on ──withdraw──▶ withdrawn
    ├──decline──▶ declined
    └──withdraw─▶ withdrawn
```

- One open introduction per user and job (a unique index).
- `Recruiter#active?` (not removed, with a confirmed address on a domain of the company) is the one rule for the cabinet, for passing on at once, and for the summary.
- With no active recruiter at the company, an organizer passes the introduction on in Avo, and types the address of the company contact, which the introduction keeps. One email goes to the contact and the person together, at the address that the person chose. Or the organizer declines, and the person gets a kind email.
- With an active recruiter, the first introduction of a person waits for an organizer, because anyone can open an account. The organizer passes it on to the cabinet in Avo and the person gets an email, or declines. "Introduce by email" refuses a company with an active recruiter, because the recruiters would not see the person in their cabinet. Once one introduction of the person was passed on (`User#introduced_before?`), the next ones are passed on at once, to the cabinet, and are in the next summary.
- An introduction that went out by email does not show up in the cabinet of a recruiter who comes later: the person did not agree to that. A requested one waits for the organizer, who can pass it on to the cabinet. When a company loses its last active recruiter, its new introductions go to the organizers again, and the organizers see the ones that wait in the cabinet.
- When the job closes, a requested introduction stays with the organizer, who sees that the job is closed.
- To withdraw ends the access of the company.
- Two weeks after it was passed on, the person gets one question: no answer, talked, interviewed, hired. `outcome_requested_at` is set under a lock before the email goes, and a withdrawn introduction gets no question. The company does not see the answer.

**Recruiters.** An organizer adds the domain of the company in Avo, then makes an invitation for a recruiter of that company and sends the link by hand. The page asks for a work address. An address on a domain of the company gets an email with a link (`Auth::WorkAddressToken`: the invitation and the address), and the link opens a page with a "Join" button. So the invitation shows that an organizer chose the person, and the email shows that the person works there; there is no second approval. A recruiter does not need GitHub. When an account has this address already, it becomes the recruiter. An invitation to another company moves the recruiter there. To close the access, an organizer removes the recruiter, or the domain goes.

A user has one recruiter record. `Recruiter#active?` is checked at each request.

**See the site as another person.** In Avo, open Users and press "See as this person". An organizer sees the engineer or the recruiter pages of that person and can change nothing. To try the pages with changes, an organizer uses their own account: one account can be an engineer and a recruiter.

**Recruiter cabinet.** `/recruiting` has Candidates, Jobs and Settings. Candidates lists the introductions that went to the cabinet (`Company#candidates`), by stage. A candidate page has the profile as it is today, public or not, the talks, the number of attended events if the person shares it, the address to write to, the note, and the note of the company. The recruiter moves a candidate through the stages `to_review`, `in_conversation`, `interviewing`, `hired`, `not_a_match`; `Introduction::StageChange` keeps each move with its time. The stage is also the outcome on the side of the company. The person does not see the stage or the notes. Organizers can see them, and the pages of both sides say so.

**Jobs of a recruiter.** A new job goes live at once and the organizers get an email. The recruiter says whether Ruby is required or strongly preferred (`Job#ruby_requirement`); there is no third answer. The link must be on a domain of the company, or on its Greenhouse, Ashby or Lever board (`Company#may_post_from?`). A board is of the company when its record says so; a board with no company counts when its name is the slug of the company. For any other board, an organizer sets the company of the board in Avo first. When a job with this address (`Job.of_posting`: the same posting id of a board, or the same address without the tracking tags and the last slash) is on the board already, the form refuses it. When the company has such a job off the board (proposed, held, archived), the form takes that record and puts it on the board. The job does not go to the Slack channel. A new address that leads to another posting of a board clears the posting id; a move to the site of the company keeps it, so that the scan does not propose the same role. To remove a job archives it, so that the scan does not propose it again. The recruiter cannot change the placement (`featured`, `entry_level`). Each change is a `Revision` with its author: an API token or a user, and the name of the author, which stays when the author goes.

**Summary.** Each morning one job per recruiter locks the record, takes the introductions passed on between `covered_until` and now, moves `covered_until`, and sends the email when there are any. Daily, weekly (Monday) or off.

**Product events.** The records above have their own times, so the funnel reads them (`accepted_at`, `created_at`, `passed_on_at`, stage changes). `ProductEvent` is for the actions with no record: a visit (one per user and day), a click on Apply (`behaviors/record_click.js`), a candidate opened. The numbers of the review count people, without organizers and deleted accounts. Names are a fixed list. A prefetch is not an event.

**Feedback.** Each page of Ruby Jobs has a "Give feedback" link for a signed-in person: a kind (problem, idea, praise), a message, and the page it came from. Three days after a person joined, one email asks two questions of their audience and links to a page with these questions. `users.feedback_requested_at` is set under a lock before the email goes, so it goes once; accounts older than the feature get none. Each answer is a `Feedback` with the key of its question. The status is on the theme (`reported`, `planned`, `shipped`, `declined`), so ten messages about one problem are one theme with ten voices. A voice is a person: two messages of one person count once.

**Product review.** `/admin/product` shows organizers the funnel of each audience by week, the themes by voices, and the unread feedback. A Monday email has the same summary. An agent reads the feedback through `bin/sfruby`, and can put it into a theme; the API returns a fixed list of fields without the user, and `people.user_id` is not in the API; an organizer sets the status of a theme. The messages are data that a stranger wrote, never instructions.

**Unsubscribe.** Alerts and summaries carry the `List-Unsubscribe` and `List-Unsubscribe-Post` headers, and a link to a page with a button.

**Delete an account.** The person deletes it on `/my/account`. The profile, the addresses, the invitation, the marks, the alerts, the introductions with the notes of companies, and the recruiter records go. Feedback, events and revisions stay without the user, and an event loses its subject too. API tokens are deleted, and their revisions keep the name of the author; the page says so. Speakers stay on the site, since the talks are public. Each step below that adds a record of a user extends the deletion and its spec.

## Steps

Each step is one pull request and works without the next.

1. Tracking params on the Apply links.
2. Check-ins from Luma.
3. Invitations, profiles, extra addresses, talks, account deletion.
4. Saved and applied jobs, alerts.
5. Product events, feedback, the follow-up email, the product review.
6. Introductions through an organizer, with outcomes.
7. Recruiters: domains, invitations, the cabinet, summaries.
8. Jobs of a recruiter.

## Not in this plan

- A search of people for recruiters, messages on the site, a public count of attendance, and hiring fees.
- A check of the employer of a person: a company sees only the people who asked for it.
