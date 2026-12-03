# Data setup

Create the minimum data that the code under test reads, and create it as few times as possible. With test-prof, data that no example changes is created once per file, not once per example: the biggest speed win in a spec.

## The project setup

`spec/rails_helper.rb`:

- **Transactional examples** (`use_transactional_fixtures`): each example rolls back its records.
- **`let_it_be` and `before_all`** (test-prof): records created once for the file, in a transaction that wraps all its examples.
- **`refind: true` is the default modifier of `let_it_be`:** each example gets a fresh copy of the record (`Model.find`), so a change in one example does not leak into the next one. You do not need to write `refind: true`; `reload: true` is a weaker option that you rarely need.
- **`create_default`** (test-prof's factory default): `create_default(:user)` makes the factories reuse one record for their `user` association, which breaks factory cascades.
- After each example, the enqueued jobs and the delivered emails are cleared.

## Where to create a record

| The record | Use |
|---|---|
| Static: no example changes it or depends on a per-example value | `let_it_be(:question) { create(:question) }` |
| Changed by the code under test, but not destroyed | `let_it_be` (the default `refind` gives each example a fresh copy) |
| Depends on a `let` (in a request spec: on `user`), or a nested context overrides it or something it depends on | `let` |
| Static setup with no name (a membership, a reaction) | `before_all { create(...) }` |
| Needed only by one example | Create it in the example |
| A value for one example (a param, a body) | `let`, changed in the example (`form_params[:name] = ""`) |

Keep data, then setup, then examples: `let_it_be`, `let`, `before_all`, `before`.

## Keep as `let` (not `let_it_be`) when

| Situation | Why |
|---|---|
| A nested context overrides it, or any record in its chain | `let_it_be` is created once, with the original dependency; the override is invisible to it |
| It depends on `user` in a request spec | `user` is a `let`, signed in for each example |
| A nested context creates a record with a unique constraint against it | The shared record stays in the database for all examples |
| Its setup uses mocks or doubles | Mocks live for one example; in `let_it_be` or `before_all` they leak ("leaked into another example") |
| Its setup depends on the time (`travel_to`) | `before_all` runs before the per-example time travel; use an explicit timestamp, or `let` / `before` |

## Factories

- Use the factory defaults and pass only the attributes that the spec reads: `create(:reply, question:, body: "<p>War and Peace</p>")`.
- Pass shared records explicitly to stop a cascade: `create(:reply, question:, user:)`, not `create(:reply)` five times (each one creates a question and a user).
- Attachments come from traits (`:with_avatar`, `:with_cover`), which use the small `spec/fixtures/images/pixel.jpeg`.
- A record with a notifier: `deliver(:reaction, reactable:)` creates it and delivers its notifier (the `notifiable` trait); it returns the Noticed event. Another notifier: `deliver(:reply, ..., via: MentionNotifier)`.
- Rich text with an image or a mention: `embed_fixture("images/pixel.jpeg")`, `mention(user)`.
- Do not create more records than the logic needs: to test a limit of 20, create 21.
- When a spec is slow, profile the factories: `FPROF=1 bundle exec rspec <file>`. A factory with a total count far above its top-level count is a cascade.

## Time

- Set the time with `travel_to`, in the example or in `before` (not in `before_all`).
- A record that a spec compares with a traveled time gets an explicit timestamp before that time: `let_it_be` creates it at the real time, so the spec passes in November and fails in December.

```ruby
let_it_be(:question) do
  create(:question, publish_date: Date.new(AppConfig.advent_year, 12, 2), active: false,
    created_at: Time.zone.local(AppConfig.advent_year, 11, 30))
end

specify "a question opens on its day" do
  travel_to Time.zone.local(AppConfig.advent_year, 12, 2, 0, 5)
  # ...
end
```

## A concern

A model concern has a spec with a temporary model (`with_model`), not one of the app models:

```ruby
describe Localizable do
  with_model :LocoMoco do
    table do |t|
      t.string :body
      t.string :original_locale
      t.json :translations, default: []
      t.timestamps null: false
    end

    model do
      include Localizable

      translates :body
    end
  end
end
```

## When a `let_it_be` conversion breaks a spec

| Symptom | Cause | Fix |
|---|---|---|
| Wrong counts or associations | A dependency is overridden in a nested context, but the `let_it_be` record has the original | Keep the chain as `let` |
| `RecordNotUnique` in a nested context | The shared record conflicts with a new one on a unique index | `let` for that record |
| "leaked into another example" | A mock or a double inside `let_it_be` / `before_all` | Records in `before_all`, mocks in `before` |
| Stale data | `refind: false` was set, or the spec holds an old object | Keep the default `refind`; reload the record you check (`user.reload`) |
