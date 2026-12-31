# Herb and ReActionView

The app renders all its templates with [Herb](https://herb-tools.dev), an HTML-aware ERB engine, through [ReActionView](https://reactionview.dev). Herb also gives the templates client state without custom JavaScript, scoped styles, component tags, and a linter.

> [!NOTE]
> Herb (0.11) and ReActionView (0.6) are young, and some of their features are experimental: scoped styles, client slots and state, instrumentation. Their output and API can change between versions. The Gemfile pins the versions; read the changelogs before you upgrade.

## Setup

`config/initializers/reactionview.rb` turns the features on:

| Setting | What it does |
|---|---|
| `intercept_erb = true` | ReActionView compiles the `.html.erb` templates of the app |
| `external_template_mode = :skip` | Gem templates (Avo, Lookbook) keep the standard ERB handler |
| `debug_mode` (development only) | Debug attributes and the dev tools panel in the page |
| `slots = true` | Reactive templates: client state and slots |
| `ComponentTags::Visitor` with `dot_notation_tags` | Component tags: `<Shared.Poll />` |
| `ScopedStyle::Visitor` with `deliver: :hoist` | Scoped styles, written once per page in `<head>` |
| `HerbExt::RegionVisitor` (ours) | The `herb:region` directive (see below) |
| `HerbExt::SerialCompilation` (ours) | One template compiles at a time. The visitors are shared objects that keep the state of the current template, so two requests that compile at once after a restart would lose scoped styles until the next restart |

## Templates

Every template compiles with Herb, so invalid HTML is a compile error, not a broken page. Each partial declares its strict locals, also when it takes none:

```erb
<%# locals: (reply:, editable: current_user.id == reply.user_id) -%>
```

## Scoped styles

A template keeps its CSS in a `<style scoped>` block. Herb adds a scope attribute to each element of the template and narrows each selector to it, so `.title` in one partial does not change `.title` in another one:

```erb
<style scoped>
  @layer components {
    .title {
      color: var(--color-brand);
    }
  }
</style>

<h1 class="title"><%= t(".title") %></h1>
```

The styles of all the templates on a page go into one `<style>` block in `<head>`, once per template. [STYLE.md](../STYLE.md) has the rules: layers, tokens, and what a scope reaches.

## Client state

A template with `<%# herb:slots client %>` can keep state in the browser. `herb:state` declares the state and its initial values, and `data-herb-*` attributes change it, with no JavaScript:

```erb
<%# herb:slots client %>
<%# herb:state (open_comments: false) %>

<div class="comments" data-open-comments="<%= open_comments %>">
  <button type="button" data-herb-toggle="open_comments">Comments</button>
  <%# ... %>
</div>
```

- `data-herb-toggle="name"` switches a boolean.
- `data-herb-set="name=value"` sets a value.
- A template can compare a state only to a literal (`open_day == "day1"`). A comparison to a local or a loop variable is a compile error, so a list of tabs built in a loop uses a behavior (`data-tabs`).
- The CSS reads the state from the attributes that the template renders (`[data-open-comments="false"] .panel { display: none }`).

We use it for the comment threads (open or closed), the edit forms of answers and comments, and the reaction picker.

## Behaviors

A behavior is a small piece of JavaScript that the Herb runtime connects to the elements with a data attribute. It is the Herb version of a Stimulus controller:

```js
// app/javascript/behaviors/poll.js
export default {
  connect(element) { /* the element is on the page */ },
  disconnect(element) { /* the element is gone */ }
}
```

`app/javascript/behaviors/index.js` registers them: `runtime.behaviors.define("data-poll", poll)`. Our behaviors:

| Attribute | What it does |
|---|---|
| `data-autosubmit` | Submits its form after the user stops typing (the job board search) |
| `data-copy` | Copies the value of the attribute to the clipboard and sets `data-copied` for a moment |
| `data-header` | Makes the header solid after the page scrolls |
| `data-jit-model` | Steps the model of a JIT (the `pages/voxel_jit` preview in Lookbook): each click adds `data-calls-per-click` calls, the blocks turn from interpreted to counted, and at `data-threshold-calls` they turn compiled (`data-compiled`) |
| `data-live-preview` | Copies what a person types in a form into the parts of the page that preview it: a field `proposal[title]` fills the element with `data-preview-of="proposal[title]"`, and an empty field shows its `data-placeholder` |
| `data-play-clip` | Swaps a video link for the YouTube player of `data-play-clip` on a click, so the video plays in place; a click with a modifier key opens the link as usual |
| `data-race` | (The `pages/voxel_race` preview in Lookbook.) Runs the race animation once half of it is on screen, and shows its replay button; does nothing under reduced motion |
| `data-sheet` | Stops a playing video and returns focus when a sheet dialog closes; keeps a sheet open through a refresh of the same page |
| `data-toast` | Hides the flash messages |

## Component tags

A component tag renders a partial with the attributes as locals:

```erb
<Shared.Poll interval="30" jitter="30" />
```

This renders `shared/_poll` with `interval: "30", jitter: "30"`.

In development, Herb adds `data-herb-debug-*` attributes to a component tag and passes them to the partial as locals. A partial that a component tag renders ends its strict locals with `**` to take them: `<%# locals: (title:, label: nil, **) -%>`.

herb-lint 0.11.3 cannot parse a closing `</Shared.X>` tag, so a component tag cannot take a block yet. Until it can, render a partial that takes a block with `render layout:`. A self-closing component tag passes with `<%# herb:disable herb-component-requires-slots, html-attribute-name-valid-characters, html-no-self-closing %>` on the same line.

`shared/_page_hero` opens every inner page: the day sky with pixel clouds, an optional plate label, the gold pixel title, a lede, and the page's stats and buttons in its block. It ends in battlements of the next section's color (`next_color`: `page`, `paper`, or `surface-muted`), on a flat ink line with `next_color: nil`, or shorter with `compact: true`. It is short on phones so that a list page shows its content near the top at 390x844: measure the content's top before you make it taller. Most pages pass a block, so all pages call it with `render`:

```erb
<%= render layout: "shared/page_hero", locals: {title: "Jobs", next_color: nil} do %>
  <%# ... %>
<% end %>
```

## Linting

`bin/bun herb-lint` checks the templates. Besides the Herb rules, the project has custom rules in `.herb/rules/` that enforce STYLE.md: no literal values in component CSS, scoped styles in `@layer components`, custom properties only in `style` attributes, no `capture`, no comments, and the email CSS rules. Lefthook runs the linter on commit.

## Dev tools

In development, the page has the ReActionView dev tools panel: the templates, the regions, and the state of the page. Herb has a language server for editors (`.dockerdev/herb-lsp` for the Docker setup).

## Our extension: `herb:region`

Herb numbers the regions of a template (the parts that client state can re-render) in the order of rendering. A partial that a Turbo Stream or a Turbo Frame renders on its own would get numbers that collide with the regions on the page. The `herb:region` directive numbers the regions of a partial from a key instead:

```erb
<%# herb:region comment %>
```

The key is a local (a record gives its `dom_id`) or a string. The same partial gets the same region ids on the page, in a stream, and in a frame. Source: `app/lib/herb_ext/`.

## Herb with Turbo

Turbo changes the page in place (morphs, frames, streams), and the Herb runtime keeps state about the page. `app/javascript/turbo-herb.js` keeps them in sync.

**Page morphs.** Page refreshes morph the page (`turbo_refreshes_with method: :morph`). The Herb runtime stops before a morph and starts again on the new page.

**Frames.** A frame takes only its `<turbo-frame>` from a response. Before the frame renders, `turbo-herb.js` adds what the frame content needs from the rest of the response: the scoped styles and the Herb template data. A frame that reloads by morphing (`refresh="morph"`) also restarts the runtime.

**Client state from the server.** The `herb_state` stream action sets the state of the template around an element:

```erb
<%= turbo_stream.herb_state dom_id(@comment), editing_comment: false %>
```

`turbo_stream.herb_state_all(selector, ...)` sets it for all the matching elements.

**Rules for streams:**

- Do not `replace` the root element of a partial: `update` a wrapper that has the id. Herb marks regions with comments around the markup, and a `replace` leaves the old markers.
- A partial that a stream or a frame renders on its own declares `herb:region`.
- A stream response has no `<head>`, so it brings no scoped styles: render only partials that are already on the page. For new content, reload a frame (the `refresh_frame` action).

**Morphing and client state.** `app/javascript/morphing.js` keeps the browser state that the server does not know during a morph:

- An element keeps the attributes listed in `data-turbo-morph-permanent-attrs` (an open thread stays open).
- An active rich text editor is not morphed (a draft stays).

## Limits to know

- `image_tag` does not resolve Active Storage objects: pass a full URL (`image_tag polymorphic_url(blob.variant(:thumb))`). Do not use `url_for`: in a view it returns a path, and a `direct` route (imgproxy-rails) loses its host.
- Action Text removes the scope attributes from attachments in rich text. The styles of rich text content (mentions) are global, in `rich_text.css`.
- Markup that is stored in rich text (the mention in the editor) is rendered by a `.html.ruby` partial, so that it has no Herb markers.

## Attributes without a value

A `nil` inside a nested `aria:` or `data:` hash renders as the text `null` (`aria-current="null"`). Name an attribute that can be `nil` flat: `"aria-current": ("page" if current)` renders it empty. An empty attribute still matches a selector such as `[data-zero]` and still starts a behavior, so compare the value (`[data-zero="true"]`), and return early in the behavior. Herb drops a `**hash` that a template passes to a helper such as `link_to`.
