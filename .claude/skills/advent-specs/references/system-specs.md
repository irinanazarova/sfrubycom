# System specs

A system spec drives the app in headless Chrome (Cuprite) and checks what the user sees: a flow, the client state, live updates. It is the slowest spec type: keep it for what only a browser can check, and keep it high-level.

## The setup

- `require "system_helper"` at the top. System specs run only when you give their path: `bundle exec rspec spec/system` (or one file).
- The app runs behind Thruster with a real AnyCable server (`capybara-thruster`), so live updates go through WebSockets as in production.
- A suite hook (`spec/support/system/precompile_assets.rb`) precompiles the assets into `public/assets-test` before the first system spec, so that compiling on the first request does not hit the timeouts. CI precompiles in its own step.
- `Capybara.default_max_wait_time` is 2 seconds.
- Debug locally: `HEADY=1` shows the browser, `SLOWMO=0.2` slows it down, `DEBUG=1` prints the Thruster and AnyCable server output.

## The structure

```ruby
require "system_helper"

describe "Comments" do
  let_it_be(:user) { create(:user, name: "Kraken") }
  let_it_be(:question) { create(:question, title: "Book of the year") }

  before { sign_in_as(user) }

  specify "user comments on an answer and mentions someone" do
    reply = create(:reply, question:, body: "<p>War and Peace</p>")

    visit question_path(question)

    within "#reply_#{reply.id}" do
      click_on "Reply"
      with_editor(".composer") { it.send_keys("Too long for a December read") }
      within(".composer") { click_on "Reply" }

      expect(page).to have_css(".comment .content", text: "Too long for a December read")
    end
  end
end
```

- The top-level `describe` names the feature. Each example is a flow, named by what the user does.
- `sign_in_as(user)` skips the sign-in steps. Test the sign-in flows themselves in `spec/system/auth/`.
- Start a flow from the user action: call the Avo action or click the button, not the mailer or the model.
- `perform_enqueued_jobs` runs the jobs that a flow enqueued (emails, translations). For emails, `capybara-email` gives `open_email(address)` and `current_email.click_link`.
- Upload `spec/fixtures/images/pixel.jpeg`: a small image keeps uploads and saves fast.
- Do not test Avo itself in the browser.

## Helpers

| Helper | Use |
|---|---|
| `sign_in_as(user)` | Sign in through the session cookie |
| `with_editor(selector) { \|editor\| ... }` | Wait for the Lexxy editor and drive it: `send_keys`, `toggle_command("bold")`, `attach_image(path)` |
| `have_editor`, `have_no_editor` | An editor is on the page, or gone (a saved form) |
| `have_turbo_stream_connected(*streamables)` | A `turbo_stream_from` subscription is active, for example `(question, :live)` |
| `using_session(:bob) { ... }` | A second user in another browser session |

## Waiting

Capybara matchers wait (up to 2 seconds); `evaluate_script` and plain Ruby do not.

- **After an action that reloads or morphs the page, wait for the new page** before the next action. The old page can still show the same button. Wait for something that only the new page has: `expect(page).to have_no_editor`, a new text. `have_no_button "Leave your answer"` is not a wait when the button is already hidden by the open form.
- **Before a broadcast, wait for the subscription:** `expect(page).to have_turbo_stream_connected(question, :live)`. A message sent before the page subscribes is lost: the history of reliable streams is off in tests (`action-cable-history-timestamp` is `0`), so that examples do not replay each other's messages.
- **A slow first render on CI:** the first page of a run can take longer than 2 seconds (compiling templates). If an example fails on CI right after an action, add `wait:` to the next matcher, not a `sleep`.
- **Never `sleep`** to wait for something. Wait for a condition.

## Live updates

- **"To others" works in system specs.** `spec/support/system/anycable_broadcasts.rb` sends each broadcast to the AnyCable server with `exclude_socket`, like the production adapter (`AnyCable::Rails.extend_adapter!` drops it). So the sender does not get its own "to others" broadcast, as in production.
- **The sender must be connected first.** The client sends its socket id (`X-Socket-ID`) only after its cable connects. If a user submits before that, the server cannot skip them. Wait for `have_turbo_stream_connected` in that user's session before the action.
- **Check what another user sees** in a second session:

```ruby
using_session(:bob) do
  sign_in_as(bob)
  visit question_path(question)
  expect(page).to have_turbo_stream_connected(question, :live)

  click_on "Leave your answer"
  with_editor(".new-reply") { it.send_keys("The Master and Margarita") }
  click_on "Save"
end

expect(page).to have_link "New replies"
```

## Client state

- Check Herb client state through the attributes that it renders (`aria-pressed`, `data-open-comments`) or through what the user sees.
- Headless Chrome has no hover capability: `@media (hover: hover)` styles do not apply. Check hover-only styles in a real browser.
- Do not test visual details (spacing, colors, animations) in system specs: check them in Lookbook or in a browser.
- Do not change the window size to make a spec pass; change the test data.

## Debugging

- **The failure screenshot shows the current session.** When an example fails inside `using_session(:bob)`, Capybara takes the screenshot after the block returns, so it shows the default session. To see the other session, save a screenshot inside the block (temporarily).
- **The AnyCable server log:** `DEBUG=1 bundle exec rspec spec/system/...` prints the server output, with the broadcasts (`stream`, `meta` with `exclude_socket`) and the connections. On CI, add `DEBUG: "1"` to the env of the system test step for one run.
- **Flaky only on CI:** suspect timing. A slower machine shows the races that a fast one hides: a broadcast before a subscription, a page refresh later than the next check, an action before the cable connects.
- **A probe:** to check a theory, write a throwaway spec (`spec/system/tmp/probe_spec.rb`) that prints the state with `page.evaluate_script`, run it, and delete the folder.
