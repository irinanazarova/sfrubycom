---
name: advent-specs
description: Write, review, and debug the RSpec specs of this app (the Advent redprint) with its conventions and test tooling. Use when a change needs specs (a feature or a fix comes with its specs), when you create or change a spec file, when you review specs, and when a spec is flaky, slow, or fails only on CI or only on some dates. Triggers on "spec", "test", "request spec", "system spec", "flaky", "N+1 test", "let_it_be", "break the code once", "Lookbook spec".
---

# Specs in this app

How we write specs here: which layer to test, the shape of each spec type, the test tooling of the app, and how to find the cause of a flaky spec. AGENTS.md ("Testing") has the short rules; this skill has the details and the reasons.

Read the reference for the spec type that you write:

| Spec type | Read |
|---|---|
| Request specs (controllers, N+1 tests) | [references/request-specs.md](references/request-specs.md) |
| System specs (browser flows, live updates) | [references/system-specs.md](references/system-specs.md) |
| Any spec that creates records | [references/data-setup.md](references/data-setup.md) |

## Choose the layer

Test the logic at the layer where it lives. A spec at a higher layer is slower and breaks when the wrapper changes.

| What you test | Spec | Location | Subject |
|---|---|---|---|
| A rule or a query of one model | Model spec | `spec/models/` | `record.method`, `Model.scope` |
| A model concern | Model spec with `with_model` | `spec/models/concerns/` | a temporary model that includes the concern |
| A write operation with side effects | Form spec | `spec/forms/` | `described_class.with(**context).new(**attrs).save` |
| Who can see or change a record | Policy spec | `spec/policies/` | `describe_rule :create?` with `succeed` / `failed`; `policy.apply_scope(Model.all, type: :active_record_relation)` for a scope |
| An LLM call | Agent spec | `spec/agents/` | `described_class.translate!(record, ...)`, with `RubyLLM::Test` stubs |
| A job | Job spec | `spec/jobs/` | `described_class.perform_now(...)` |
| Who gets a notification | Notifier spec | `spec/notifiers/` | `described_class.with(record:).deliver` |
| The content of an email | Mailer spec | `spec/mailers/` | `described_class.with(...).method`, then `html_part` / `text_part` |
| An Avo action | Avo spec | `spec/avo/resources/` | `action.handle(query:, fields:)`, then `action.response[:messages]` |
| A controller concern | Controller spec | `spec/controllers/` | an anonymous `controller do ... end` that renders plain text or JSON |
| Code in `app/lib` | Lib spec | `spec/lib/` | the class or module |
| An HTTP endpoint: status, redirect, database changes, N+1 | Request spec | `spec/requests/` | the response |
| A user flow, what the user sees, client state, live updates | System spec | `spec/system/` | the page |
| A partial renders in all its states | Lookbook preview | `lookbook/previews/` | `bin/rails lookbook:spec` |

Rules:

- **Keep handlers thin.** A controller action is HTTP glue. Test the logic in the model, form, or agent spec, and give the request spec the status, the redirect, and the database change.
- **Test that a caller enqueues, not what the job does.** The form spec checks `have_enqueued_job(AnalyzeContentJob)`; the job spec checks what the job does. Do not run jobs inline in a form spec.
- **Check a broadcast where it is sent.** In a form, job, or request spec, use `have_broadcasted_turbo_stream_to(record, :live, action: :update, target: ...)` (`spec/support/matchers.rb`). It works with the test adapter, which ignores `broadcasting_to_others`. Check that the page updates in a system spec.
- **Content of a page goes to a system spec**, not a request spec. A request spec does not check HTML.

## The shape of a spec

- `describe`, not `RSpec.describe`. No type tags: `rails_helper` infers the type from the folder.
- A spec other than a request spec has the class under test as the top-level `describe` argument and groups examples by method: `describe "#save"`, `describe ".detect!"`.
- A request spec has the path as the top-level argument and one `describe` per action (see the reference).
- Use `specify` for the main case, and `specify "<what is different>"` for a variant (`specify "already translated"`). Use `it "..."` when the sentence reads better.
- No `def` in spec files: no helper methods. Put the setup in the example, in `let`/`let_it_be`, in `before_all`, or in factory traits. Shared helpers go to `spec/support/`, and only when several spec files need them.
- No pending examples, no `skip`.
- No code comments, except to explain a non-obvious workaround.

Order the declarations in a block from stable to volatile, so the reader learns what exists before what happens:

1. `subject` (named, `subject(:action)`, when examples refer to it)
2. `let_it_be`
3. `let`
4. `before_all`
5. `before` / `around`
6. examples
7. nested `describe` / `context`

## The tooling of the app

| Tool | Use |
|---|---|
| FactoryBot (`spec/factories/`) | `create`, `build`, `build_stubbed`. Traits for attachments: `:with_avatar`, `:with_cover`. |
| `deliver` strategy (`spec/support/factory_bot/deliver_strategy.rb`) | `deliver(:reaction, reactable:)` creates the record and delivers its notifier; `via: MentionNotifier` for another one. A factory of a record with a notifier includes the `notifiable` trait. |
| test-prof | `let_it_be` (with `refind: true` by default), `before_all`, `create_default`. See [references/data-setup.md](references/data-setup.md). |
| `with_model` | A temporary table and model for a concern spec. |
| `n_plus_one_control` | `:n_plus_one` contexts in request specs. |
| `AppConfig.with` | Another config value for one spec: `around { \|ex\| AppConfig.with(advent_days: 24, &ex) }`. |
| `travel_to` | Set the time. |
| `RubyLLM::Test` (`spec/support/ruby_llm.rb`) | `stub_response({...})` for a chat answer, `stub_paint(path)` for an image; `last_request`, `requests`, `paint_requests` to check what was sent. It resets before each example. No real LLM calls in specs. |
| Action Text helpers (`spec/support/action_text_helpers.rb`) | `embed_fixture("images/pixel.jpeg")` for an image in rich text, `mention(user)` for a mention. |
| `have_broadcasted_turbo_stream_to` | A Turbo Stream broadcast with its action and target. |
| `not_change` | The negated `change` matcher, for compound expectations: `.to change(a, :count).and not_change(b, :count)`. |
| `spec/fixtures/images/pixel.jpeg` | A 2×2 image for uploads and attachments. Use it, not a photo: uploads and variants stay fast. |

## Rules that keep the suite reliable

- **Specs pass on any day of the year.** The app depends on the date (December, the advent days). Set the time with `travel_to`. A record that a spec compares with a traveled time gets an explicit timestamp before that time (`created_at: Time.zone.local(AppConfig.advent_year, 11, 30)`): `let_it_be` creates records at the real time.
- **Specs pass in a customized app.** The `test` section of `config/app.yml` has its own values and does not inherit `default`. Do not change it when you customize the app. A spec that needs another value uses `AppConfig.with`.
- **Make sure that each new test can fail.** Break the code once (remove the line that the test covers), run the test, see it fail, and restore the code. A test that passes with the code broken tests nothing.
- **No real network.** LLM calls go through `RubyLLM::Test`. OAuth uses OmniAuth test mode.
- **Do not stub the app's own code** when a stub at the boundary works: stub the LLM answer (`RubyLLM::Test.stub_response("Sorry, I cannot help with that.")`), not `TranslatorAgent.detect!`. Stub our own code only to keep a spec at its layer (a job spec that checks the call to an agent).

## Red flags

| Pattern | Why | Fix |
|---|---|---|
| A request spec that checks the HTML | Content belongs to system specs; HTML checks break on every template change | Check the status, the redirect, and the database; move the content check to a system spec |
| `let(:x) { create(...) }` for data that no example changes | N examples, N inserts | `let_it_be` (see the data-setup reference) |
| A big photo as an upload fixture | Slow uploads and variants; slow saves on CI | `spec/fixtures/images/pixel.jpeg` |
| `sleep` in a spec | Waits for nothing; flaky on a slow runner | Wait for a condition: a Capybara matcher, `have_turbo_stream_connected` |
| A record compared with a traveled time, created at the real time | Fails on some dates only | An explicit timestamp before the traveled time |
| A spec that depends on `config/app.yml` values | Fails in a customized app | The `test` section, or `AppConfig.with` |
| `allow_any_instance_of` | Unclear which object is stubbed | Stub a class method at the boundary, or pass the object |
| Changing the window size to make a system spec pass | Hides a layout problem | Change the test data (for example, more text to make the page scroll) |

## Flaky or failing only on CI

1. **Reproduce the order:** `bundle exec rspec --seed <seed>`; isolate with `--bisect`.
2. **A date-dependent failure?** Look for records compared with `travel_to` times (see "Rules").
3. **A config-dependent failure?** Run with other values through Anyway Config env variables, for example `APP_OAUTH_REGISTRATION=closed APP_CONTENT_LOCALES=en,ru bundle exec rspec`.
4. **A system spec:** read [references/system-specs.md](references/system-specs.md) ("Debugging"): waits, live updates, and how to see the AnyCable server log.
5. **Find slow examples:** `bundle exec rspec --profile 10`. Factory hotspots: `FPROF=1 bundle exec rspec <file>` (a large gap between top-level and total counts is a factory cascade). SQL: `EVENT_PROF=sql.active_record bundle exec rspec <file>`.

To check a theory, write a throwaway spec in a `tmp/` folder (`spec/system/tmp/probe_spec.rb`), print what you need, and delete the folder after. Do not leave probe specs or debug output in the suite.

## Run the specs

- `bundle exec rspec`: all specs except system specs.
- `bundle exec rspec spec/system`: system specs (only when you give their path). A suite hook precompiles the assets first.
- `bin/rails lookbook:spec`: the Lookbook smoke spec renders every preview (and fails when a preview writes to the database).
- One example: `bundle exec rspec spec/path/to/file_spec.rb:LINE`.

Run the specs before you report a change as done: the Stop hook runs linters and archspec, not the specs.
