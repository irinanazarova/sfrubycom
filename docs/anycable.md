# AnyCable

[AnyCable](https://anycable.io) serves the WebSockets of the app instead of the Action Cable server. All the live features go through it: new answers and comments, reactions, notifications, translations, typing indicators, and who is on the page.

## How it runs

The AnyCable server (`anycable-go`) is a separate process, but you do not start it yourself:

| Where | How |
|---|---|
| Development | The Puma plugin starts it with the app: `bin/dev` sets `ANYCABLE_IN_PUMA=1` (`config/puma.rb`) |
| Production | [AnyCable Thruster](https://github.com/anycable/thruster) runs it next to Puma: `bin/thrust bin/rails server` (the Dockerfile `CMD`, or the `web` line of the `Procfile`), with the settings of `anycable.production.toml` |
| System tests | [capybara-thruster](https://github.com/anycable/capybara-thruster) runs the app with Thruster and AnyCable (`spec/system_helper.rb`) |

## Configuration

Two files configure the two sides in development:

- `anycable.toml`: the AnyCable server.
- `config/anycable.yml`: the Rails side (`anycable-rails`).

The `secret` must be the same in both. It signs the JWT tokens and the stream names. Each value can come from an env variable too (`ANYCABLE_SECRET`, `ANYCABLE_PRESETS`, and so on).

| Setting (`anycable.toml`) | Value | Why |
|---|---|---|
| `presets` | `["broker"]` | Reliable streams, presence, session recovery |
| `broadcast_adapters` | `["http"]` | Rails sends broadcasts to the server over HTTP |
| `[jwt] force` | `true` | Every connection needs a token (every page requires a login) |
| `[rpc] implementation` | `"none"` | No RPC: the server does not call Rails |
| `[streams] turbo` | `true` | Turbo Streams signed stream names |
| `[streams] whisper` | `true` | Client-to-client messages (typing) |

In production, the server reads `anycable.production.toml` (the same settings, without the development secret and debug logs), and Rails sends broadcasts to `http://localhost:8080/_broadcast`. `bin/rails checks:cable` checks that connection. See [production.md](production.md#5-anycable).

## No RPC: JWT and signed streams

The app has no Action Cable channel classes. It uses only Turbo Streams, so the AnyCable server does not need to call Rails:

- **Authentication:** the layout renders a JWT with the user id (`action_cable_with_jwt_meta_tag`), and the client sends it on connect.
- **Subscriptions:** `turbo_stream_from` renders a signed stream name. The server checks the signature itself.

## The client

`app/javascript/cable.js` creates one cable for the page with `@anycable/web` and the extended protocol (`actioncable-v1-ext-json`), which the features below need. `@anycable/turbo-stream` connects Turbo to it (in `application.js`):

```js
start(cable, { delayedUnsubscribe: true, requestSocketIDHeader: true, presence: true })
```

- `delayedUnsubscribe`: a page change does not resubscribe to the streams that the new page has too.
- `requestSocketIDHeader`: requests send the socket id, so the server can skip the sender (see below).
- `presence`: turns on the presence element.

## Streams

| Stream | Who subscribes | What comes |
|---|---|---|
| `[question, :live]` | The question page | New answers (a banner), reactions, comment counters |
| `[reply, :comments]` | An open comment thread | "Reload the thread", typing indicators |
| `[user, :notifications]` | Every page of a user | The notification bell |
| `[record, user]` | A page that waits for a translation | The translation result |
| `[question, :presence]`, `[:calendar, :presence]` | The question page, the calendar | Who is on the page |

## Features we use

### Broadcasts to others

A user who makes a change already sees it in the response. The broadcast skips the sender:

```ruby
AnyCable::Rails.broadcasting_to_others do
  Turbo::StreamsChannel.broadcast_action_to(reply, :comments, action: :refresh_frame, target: dom_id(reply, :comments))
end
```

### Batched broadcasts

Several broadcasts of one change go to the server in one HTTP request:

```ruby
AnyCable.broadcast_adapter.batching do
  # several broadcast_*_to calls
end
```

### Reliable streams

The broker keeps the recent history of each stream. A client that reconnects, or that subscribes a moment after the page loads, gets the messages that it missed. The layout sets the start of the history to the page render time (the `action-cable-history-timestamp` meta tag), so nothing gets lost between the render and the subscription. System tests turn the history off (the timestamp is `0`): examples share records and streams, and a new page must not replay the messages of the previous example.

### Background results

The "Translate" button starts a job, and the response subscribes the page to `[record, user]`. The job broadcasts the result to this stream, only for that user.

### Whispers: typing indicators

A whisper is a message from one client to the other subscribers of a stream. Rails does not see it, and nothing is stored. The `typing` behavior whispers `{event: "typing"}` to the thread stream while you type a comment; the other viewers show "Alice is typing".

### Presence: who is on the page

`<turbo-cable-presence-source>` (`shared/_presence`) joins the presence of a stream, and shows the avatars of the other users there. Each user's own avatar is a template inside the element; the element sends it to the others when it joins. A user who leaves disappears after the presence TTL (15 seconds by default), so a page reload does not make an avatar blink.

### Custom stream actions

Two Turbo Stream actions of the app work over AnyCable like the standard ones:

- `refresh_frame`: reload a frame by morphing (`app/javascript/morphing.js`).
- `herb_state`: set the Herb client state of a template (see [herb.md](herb.md#herb-with-turbo)).

## Tests

- Unit and request specs use the `test` adapter: `have_broadcasted_turbo_stream_to` checks a broadcast (it ignores `broadcasting_to_others`).
- System specs run against a real AnyCable server. Wait for a subscription before you trigger a broadcast: `expect(page).to have_turbo_stream_connected(reply, user)`.
