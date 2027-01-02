# Style guide: UI and CSS

This document describes how the app is styled. Read it before you change a template or a stylesheet. Emails have their own stylesheet and rules: `app/views/mailers/email.css.spec.md`. The roles of text and space (what each one is for, for designers too) are in [docs/design-system.md](docs/design-system.md). For the values, read the CSS files.

## Overview

- The app uses plain CSS. There is no CSS framework and no build step: Propshaft serves the files as they are.
- Global styles are in `app/assets/stylesheets/`. Each file puts its rules into a cascade layer.
- A template (a page or a partial) keeps its own styles in a `<style scoped>` block.
- Component CSS uses design tokens only.

## The site and the conference archive

The site has two looks, and `<html data-design-system>` names the look of a page:

- `field-guide`: the live site, every page that is not in the archive. The home page, `/why-ruby` and `/ruby-vs-python` have the look; the other live pages still have pixel parts (`shared/_page_hero`, the `px-` classes) and move to it one by one. Pale day sky, Martian Grotesk headings, ink-bordered boxes with hard shadows, soft voxel art.
- `archive`: the sites of past conferences as they were on their last day (`/2026`, `/speakers-2026`, `/sponsor-2026`, `/schedule-2025`, `/speakers-2025`, `/sponsors-2025`). The pixel look: the blue pixel sky, Press Start titles, pixel clouds and crenels.

An archive page uses the `archive` layout (`layout "archive"` in its controller). The layout sets `data-design-system="archive"` and renders the chrome of the archive (`archive/_header`, `archive/_footer`, `archive/_tab_bar`); `layouts/_flash` and `layouts/_impersonation` are the only parts it shares with the live site. An archive HTML template renders only partials that the live site does not render: the partials of `app/views/archive/` (copies of the partials that both sites used: `_page_hero`, `_sheet`, `_room`, `_package`, `_wall`, and `_social_link`, which only the archive uses) and the partials that only the archive has (`schedules/`, `schedule_blocks/`, `talks/_sheet`, `conference/lineups/`, `conference_pages/`, `sponsor_pages/_sold_out_2025`). So a change to a live partial does not change the look of the archive. The Markdown twins of `/2026` and `/sponsor-2026` still render the live `sponsor_tiers/_wall.md` and `sponsor_packages/_package.md`, so a change to their text changes those twins too.

A page changes its `data-design-system` with a full page load: the layout puts the value in `<meta name="design-system" data-turbo-track="reload">`, and Turbo reloads the page when a tracked element of the next page differs. Turbo copies only `lang` and `dir` of the new `<html>`, so without the reload a click from the live site would keep the old value on an archive page. A Lookbook preview of an archive partial uses `layout "lookbook/archive_preview"`, which sets the same value.

Do not change the archive. Fix a broken link, a wrong fact or an accessibility defect in it, nothing more. The global styles (`app/assets/stylesheets/`) are shared: before you change a token value or a global class, make sure the archive does not use it, or keep its old value for the archive under `[data-design-system="archive"]`. Compare screenshots of the archive pages before and after such a change.

## Layers

The layout links all files in `app/assets/stylesheets/` in alphabetical order. `application.css` loads first and sets the order of the layers. A later layer wins over an earlier one.

| Layer | Where | Contents |
|---|---|---|
| `reset` | `reset.css` | A small reset of browser defaults |
| `theme` | `palette.css`, `theme.css`, `tokens.css` | The palette, the theme, and the design tokens |
| `vendor` | `rich_text.css` | The Lexxy styles (rich text content and editor), with their colors mapped to the tokens |
| `base` | `base.css`, `forms.css`, `pixel.css`, `transitions.css`, `typography.css` | Element styles, icons, the page layout (`.page`), form controls (inputs, `select`, `textarea`, checkboxes and radios), the form layout (`.form`, `.field`, `.field-error`, `.checkbox`, `.form-actions`), the 8-bit components (`.px-card`, `.px-btn`, `.px-plate`, the skies, the crenels), the view transitions between pages, the text roles (`.text-*`), and buttons (`.button`, `.button-secondary`, `.button-block`; `.button-github` and `.button-google` for the sign-in buttons). A `.button` is a smaller `.px-btn`: gold with ink text, an ink frame and a pixel shadow, 44px tall like every input. A `.px-btn` takes a color variant: `--gold` for the one main action of a section (tickets, apply), `--ink` for a call to action beside it or on its own (submit a talk, host the meetup, join Slack), `--white` and `--sky` for the rest. Disabled controls and buttons (`disabled`, `aria-disabled="true"`) use `--opacity-disabled` |
| `components` | `<style scoped>` in templates | Styles of one page or partial |
| `utilities` | `utilities.css` | Small helper classes |

Add a utility class only when a template uses it. `.tap-press` gives a primary action a pressed state on touch screens. `.tap-hit` gives a small control a 44px tap area on touch screens; do not use it on controls closer than 44px apart: give those real height.

## Theme and tokens

- `theme.css` has only the values that a new brand changes (the "knobs", `--theme-*`). `tokens.css` makes all other tokens from them.
- The palette comes from the pixel logo (`public/logo8bit.png`), sampled pixel-exact into `config/palette.yml`. The YAML keeps hex, because the sprite and sky generators need RGB bytes. `bin/rails design:palette` writes `palette.css` (OKLCH) from it: do not edit `palette.css` by hand. Third-party brand colors (Slack, LinkedIn) are in the palette too, so no raw color gets into a template.
- The knobs of SF Ruby:

  | Knob | For |
  |---|---|
  | `--theme-brand`, `--theme-brand-hover`, `--theme-on-brand` | Links and the focus ring: the coral of the logo letters. On the sky, where coral has no contrast, a focus ring is ink |
  | `--theme-ink` | Outlines and hard shadows: the logo is drawn in black ink |
  | `--theme-page`, `--theme-text` | The page background and the text |
  | `--theme-font-sans` | Body text: Martian Mono, its fixed width matches the pixel grid |
  | `--theme-font-display` | Headings: Martian Grotesk. `base.css` sets it on every `h1`, `h2` and `h3`, so a heading with a text role (`.text-card-title`) needs no font of its own; `.px-font` still wins for a pixel heading |
  | `--theme-font-pixel` | Short display strings: Press Start 2P. It has one weight: never make it bold or italic |
  | `--theme-radius` | `0rem`: everything is square. Keep the unit, because the tokens use it in `calc()` |
  | `--theme-pixel` | The ink border of cards and buttons, and the hard shadow under them |
  | `--theme-space` | The density: the base unit of spacing and component sizes |
- Templates use the tokens from `tokens.css`, never the `--theme-*` values.
- Colors use OKLCH. The theme sets a hue and a chroma for each color. `tokens.css` sets the lightness of each tint, so a new hue gives a full set of light and dark colors. Pick values at https://oklch.com.
- In components, use the semantic colors (brand, surface, text, border), not the palette (`--color-primary`, `--color-white`, the gray tints). When no semantic color fits, add one to `tokens.css` and to `config/design_system.yml`. Only the customizable components (`shared/_logo`, `layouts/_decorations`) use the palette.
- `--color-page` is the page background; `--color-surface` is the background of cards, inputs, and popovers on it. Text and icons on a brand background use `--color-on-brand`, not `--color-white`. The theme sets the brand, the text on it, and the page for each mode (`--theme-brand-light`, `--theme-brand-dark`, and so on).
- Web fonts are self-hosted in `app/assets/fonts/`; `theme.css` declares them (`@font-face`) and sets `--theme-font-sans` and `--theme-font-mono`.
- Emails, the admin panel (Avo), and `public/icon.png` cannot read the tokens: they keep copies. After a change to the theme, update `email.css` (see `email.css.spec.md`; the `email-css-stylesheet` lint rule checks its values), the Avo accent colors (`config/initializers/avo.rb`), and `icon.png` (render it from `icon.svg`).
- `--theme-space` sets the density. Spacing and component sizes are multiples of it. Layout widths, hairlines, blur, and shadows do not scale.

## Values

- Component CSS has no absolute values (`1.5rem`, `12px`, `#fff`, `oklch(...)`). Only `theme.css` and `tokens.css` have them.
- Templates use roles, never the steps of a scale: spacing roles (`--gap-*`, `--padding-*`, ...) for space and the text classes (`.text-*`) for text. `--space-N` and `--text-*` are primitives for `tokens.css` only (see "Typography" and "Spacing roles").
- Size tokens have semantic names by component kind (`--avatar-sm`, `--icon-md`), not a general scale. Name a new token by its role, not by its value. Make it from `--space` when it must scale with the density.
- Exception: breakpoints in media conditions (`@media (width >= 40rem)`), since custom properties do not work there. The common ones: `40rem` (phones to tablets), `48rem`, `56rem` (the two columns of a home page section and the home hero), `64rem`, `72rem` (the header's full navigation; below it, the tab bar) and `80rem`.
- Exception: optional, self-contained components (for example, `layouts/_decorations`) can keep their own values.
- Exception: scene art keeps its own positions and sizes (the clouds of `shared/_page_hero` and `conference_teams/_room`, and of their copies `archive/_page_hero` and `archive/_room`), with `<%# herb:disable style-no-literal-values all %>`.

## Typography

Each kind of text has a role: a class in `typography.css` that sets the size, the line height, and the weight (not the color). Put the class on the element in the markup:

```erb
<h1 class="title text-page-title"><%= question.title %></h1>
<time class="date text-meta" datetime="...">...</time>
```

| Class | Use for |
|---|---|
| `.text-page-title` | The title of a page (larger from 40rem) |
| `.text-section-title` | The title of a section |
| `.text-card-title` | The title in a card |
| `.text-reading` | The text of a blog post |
| `.text-pixel-stat` | A big number in a blog post |
| `.text-lead` | An introduction or a main text larger than the body |
| `.text-body`, `.text-body-sm` | Body text, secondary text (hints, messages) |
| `.text-label` | Names, labels, buttons |
| `.text-meta` | Small details: dates, counts |
| `.text-badge` | Text in a badge or a counter |

- Use the class. Scoped CSS can override it for a one-off, with the role tokens (`--font-<role>-size`, `--font-<role>-leading`, `--font-<role>-weight`) or a weight token (`--font-weight-medium`). For example, a date is `.text-meta`, and from 40rem it uses `--font-body-sm-size`.
- `font-size`, `line-height`, and `font-weight` in scoped CSS take a token (a role, an icon size, a component variable such as `--avatar-size`), never a literal or a `--text-*` primitive. Exceptions: `inherit` and `line-height: 1`.
- A new kind of text needs a new role: the tokens in `tokens.css`, the class in `typography.css`, and its purpose in `config/design_system.yml`.

## Spacing roles

Space has roles: the token says what the space is for, not how big it is. Pick the role of the space, never a step of the scale (`--space-4`). The roles and their purposes are in `config/design_system.yml`; Lookbook (Design System → Spacing) shows them with their steps.

| Prefix | For | Examples |
|---|---|---|
| `--gap-*` | The space between items (`gap`, and margins between stacked items) | `--gap-inline` (avatar and name), `--gap-card`, `--gap-list`, `--gap-page` |
| `--padding-*` | The inside of a box | `--padding-card`, `--padding-row-block`, `--padding-banner-inline` |
| `--indent-*` | An indent | `--indent-thread`, `--indent-list` |
| `--offset-*` | The position of a floating or overlapping element | `--offset-popover`, `--offset-count` |
| `--overlap-*` | How much items overlap | `--overlap-avatar` |

- A value that two roles share today can change for one role later. Do not use a role for another purpose because its value fits.
- Make a derived space from roles and sizes: the footer of a reply lines up with the text after the avatar, `calc(var(--avatar-sm) + var(--gap-inline))`.
- A new role needs a token in `tokens.css` (from a `--space-N`) and its purpose in `config/design_system.yml`. The same goes for any new token (a color, a size): `lookbook/spec/design_system_spec.rb` checks that the YAML lists every token of `tokens.css`. Lookbook (Design System) shows the roles with their purpose and the templates that use them.
- Global layout classes: `.page` (the root of a page: a column of sections, centered, with the page padding; the page sets its `max-width`) and `.form-actions` (the buttons at the end of a form). Use them instead of copies in scoped CSS.

## Scoped styles

Herb (`config/initializers/reactionview.rb`) adds a `data-herb-scope-*` attribute to each element that a template writes, and the same attribute to each selector of its `<style scoped>` block. Herb writes each block once per page, in `<head>`. A Turbo Frame response brings the blocks of what it renders, and `app/javascript/turbo-herb.js` adds them to the page. A Turbo Stream response has no `<head>`, so its blocks are lost: a stream renders only partials that are already on the page. For new content, reload the frame (`refresh_frame`).

### Rules

1. Put one `<style scoped>` block at the top level of a template, after the strict locals.
2. Put all rules of the block in `@layer components { ... }`. Rules outside a layer win over all layers, utilities too.
3. Write static CSS. Herb does not scope a block with ERB in it.
4. Use class selectors. CSS nesting is available (`&:hover`, `@media` inside a rule).
5. Do not use a scoped block for markup inside rich text (the partials of Action Text attachments, such as a mention): Action Text removes the scope attributes when it renders an attachment, and Lexxy stores the editor markup as it is. Style it in `rich_text.css` by the content type of the attachment (`action-text-attachment[content-type="application/vnd.actiontext.mention"]`).

### What a scope reaches

Only the markup that the template writes. These do not get the scope attribute:

- The markup of a rendered partial (it has its own scope).
- Markup that a helper returns as a ready string, for example the `<svg>` from `svg`.
- The output of `raw`, `html_safe`, and `yield`.

Herb compiles some helpers (`link_to`, `image_tag`) to HTML, and these get the scope attribute. `mail_to` does not get it: write `link_to "Email us", mailto_url(email, subject: "...")`. Inside a `render layout: ... do` block, `link_to` does not get it either, and herb-lint does not report this: write an `<a>` tag there. Form helpers (`form_with`, `button_to`) do not: use the global classes from `forms.css` (`form_with ..., class: "form"`), or style an element inside the form.

Herb adds the attribute only to the last part of a selector (the element that you style). An ancestor in a selector can be outside the template.

### Patterns

**Style a child partial: use a wrapper.** You cannot style the root element of a rendered partial from the parent. Put a wrapper element around the render call, and style the wrapper.

**React to the context: use `:is()`.** Write the condition in the component, not in the parent. For example, the logo changes its color in a hovered link:

```css
.logo:is(a:hover *) {
  color: var(--color-brand-hover);
}
```

Do not couple two templates with a custom property that one sets and the other reads.

**Show and hide with client state.** For a part that a button shows or hides (a form, an editor), render it always and bind the state to an attribute of the root: `data-open-comments="<%= open_comments %>"` with `herb:state (open_comments: false)` and `data-herb-set="open_comments=true"` on the button. Hide the part in scoped CSS: `.panel:is([data-open-comments="false"] *) { display: none; }`.

Name a state and its attribute after the thing it is about (`editing_reply`, `editing_comment`, `open_comments`), never a bare `open` or `editing`. Stateful partials nest (a comment in a reply): an action with a state name that an outer partial also declares changes the outer state, and the `:is([data-…] *)` selector also matches an outer element with the same attribute.

**Client state and page refreshes.** The question page refreshes by morphing (`turbo_refreshes_with(method: :morph, scroll: :preserve)`), and a frame with `refresh="morph"` (a comment thread) morphs when it reloads. A morph sets each state attribute to the value from the server. To keep a state that the server does not know (an open thread, an open editor), list its attribute on the element: `data-turbo-morph-permanent-attrs="data-open-comments"`. When a save must reset a kept state, the response sets it with the `herb_state` Turbo Stream action (`turbo_stream.herb_state(dom_id(comment), editing_comment: false)`). `app/javascript/morphing.js` keeps the listed attributes and keeps active Lexxy editors (focused, or with changes that are not submitted); it replaces the other editors. `app/javascript/turbo-herb.js` restarts the Herb runtime around page and frame morphs (ReActionView does not follow a morph yet).

**Turbo Streams and client state.** Herb marks the regions and the slots of a template with HTML comments around the rendered markup, not only on its root element. A Turbo Stream must not cut through these markers:

- Do not `replace` the root element of a partial: the old markers stay and collide with the new ones. Render the partial in a wrapper that has the id, and `update` the wrapper: `<div id="<%= dom_id(reply, :reactions) %>"><%= render "reactions/reactions", reactable: reply %></div>` with `turbo_stream.update(dom_id(reply, :reactions), partial: "reactions/reactions", …)`.
- A partial that a Turbo Stream or a Turbo Frame renders on its own declares `<%# herb:region record %>`, if it has client state. Its region ids then do not collide with the regions of the page.
- To change client state, use the `herb_state` action, not a stream that changes the markup.
- `append` and `prepend` into an element whose content is a Herb slot can put the new markup outside the slot markers (development renders the slot markers as comments). Use them only in a frame that reloads by morphing (the comment thread): the reload puts the markers in order again.

**Page transitions.** Navigations use Turbo's built-in view transitions (`<meta name="view-transition">` in the layout, not in test). A page refresh (a visit to the current URL) skips the transition (`morphing.js`): a transition draws the page as snapshots for a moment, and the snapshots lose live effects such as the header blur. To morph an element between pages, give it the same `view-transition-name` on both pages: the root element sets the name in a custom property (`style="--cover-transition: question-<%= question.id %>-cover"`), and the scoped CSS reads it (`view-transition-name: var(--cover-transition)`). A name must be unique among the rendered elements; a hidden layout (`display: none`) does not count. Name the whole block that should move (a cover with its overlay), not only the image inside it: unnamed parts fade with the page and blink. A block that changes its proportions gets a `view-transition-class` with a fill rule in `transitions.css` (`question-cover`). `transitions.css` has the global `::view-transition-*` rules (reduced motion).

**Data attributes of helpers.** Herb compiles a shorthand value in the `data:` hash of `image_tag` to the text of a hash (`data: {organizer:}` gives `data-organizer="{&quot;organizer&quot;:true}"`). Write the value: `data: {organizer: organizer}`. Herb also keeps a `nil` attribute of `tag.attributes`, `tag.div` and the other `tag` helpers: `"data-play-clip": nil` gives `data-play-clip=""`, and `data: {median: nil}` gives `data-median="null"`. A behavior attaches to the attribute whatever its value, so a behavior that reads a value returns at once when it is empty (`behaviors/play_clip.js`, `deep_link.js`, `record_click.js`); a state that CSS selects by presence is a literal attribute in an `if` branch, or a value that CSS compares (`data-median="<%= median.present? %>"` with `[data-median="true"]`).

**Active Storage images.** Herb compiles `image_tag` to HTML with `image_path`, which cannot resolve an Active Storage object: pass a full URL, `image_tag polymorphic_url(blob.variant(:thumb))` (not `url_for`: in a view it returns a path, and the imgproxy host is lost).

**Links inside copy that a template keeps in a Ruby list.** A link that `link_to` or `tag` builds inside a Ruby expression (`safe_join`) is a ready string, so it has no scope attribute and no style. Write the text as an array of segments and render it with `shared/_segments` (`["See ", {link: "/sponsor-2027", href: sponsor_2027_path}, "."]`; also `{strong:}`, `{em:}`, `{aside:}`), which styles the link in its own scope.

**Icons.** The `svg` helper (avo-icons, Tabler set) returns markup without the scope. `base.css` gives icons the size `1em` and the color `currentColor`. To size or color an icon, set `font-size` and `color` on a scoped element around it. A button sizes its icon (`--icon-sm`). Next to pixel text, use a `pixel/` icon (`svg "pixel/play"`): it is drawn on the grid of the pixel font, as tall as a letter. A text character such as ▶ comes from another font and sits lower.

**Company logos.** A company logo is its `:card` variant: `image_tag polymorphic_url(company.logo.variant(:card))` with the `width` and `height` of `logo_card_size(company)` (`CompaniesHelper`: the size of the variant, from the blob's metadata), so the page keeps its layout while the logos load. The CSS of the image sets `width: auto` and `height: auto` with its own `max-width` and `max-height`, so the attributes give the proportions and the CSS gives the size.

**Filter chips.** A filter is a row of chip links with `aria-current`. The active chip keeps the color of its page: gold with a pixel shadow on /jobs, the brand color on /news, ink (`--color-on-ink` text) on /videos, where each category chip also shows its `videos/_category_dot`.

**Brand logos.** Third-party logos (GitHub, Google) are SVG files in `app/assets/svgs/brands/`, with `class="icon"`; render them with the same helper (`svg "brands/github"`). Keep the brand colors of a logo in its file. The colors of the brand buttons are tokens in `tokens.css` (`--color-github*`, `--color-google*`), from the brand guidelines.

**A ticker scrolls two identical groups.** `sponsor_tiers/_ticker` slides its two groups one group's width to the left (`--animation-ticker-scroll`, still under reduced motion), and the second group takes the place of the first, so the loop has no seam. The second group is `aria-hidden` and has no links, so a screen reader reads each brand once and the keyboard reaches each link once. Each group repeats its content enough times to be wider than a wide screen. Every image in a group has its intrinsic `width` and `height` and `loading="eager"`: an image that loads late changes the width of its group in the middle of the animation, and Safari then jumps.

**Variants: pass a name, map it to a token.** herb-lint cannot match a selector to a dynamic class or attribute value. So a partial takes a variant name in its strict locals and sets a custom property from a token:

```erb
<%# locals: (user:, size: :md) -%>
<span class="avatar" style="--avatar-size: var(--avatar-<%= size %>)">
```

## Light and dark mode

- Colors for the two modes use `light-dark()` in `tokens.css`. Components that use the semantic colors get both modes.
- The mode follows the system setting, or `data-theme="light|dark"` on `<html>` (the theme toggle).
- To show an element in one mode only, use `display: var(--display-in-dark)` or `display: var(--display-in-light)`.
- Stop animations when the user asks for reduced motion (`prefers-reduced-motion`).

## Templates

- Every partial declares strict locals, also `<%# locals: () -%>` when it takes none.
- Extract reusable markup into a partial (for example, `shared/_logo`). Do not use `capture`.
- Keep the view logic in the view when nothing else uses it. Do not make a helper for one template.
- No `title` attributes: they are invisible on touch screens and to most keyboard users. A control with only an icon gets its name as `<span class="sr-only">` text inside it (`<%= svg "tabler/outline/trash" %><span class="sr-only"><%= t(".delete") %></span>`). Extra information (a hint, a time) goes into sr-only text, or on the page.
- An image has `alt`; a picture made of text (the letter of an avatar without a photo) has `role="img"` and `aria-label`.

## Linting

`bin/bun herb-lint` checks the templates (also on `pre-commit` and in CI). Our own rules in `.herb/rules/` enforce this guide:

| Rule | Checks |
|---|---|
| `style-no-literal-values` | No color or length literals in `<style scoped>` |
| `style-no-theme-variables` | No `var(--theme-*)` in templates |
| `style-require-layer` | All rules of a `<style scoped>` block are in a layer |
| `style-require-scoped` | No `<style>` without `scoped` in templates (except the mailer layout) |
| `style-attribute-custom-properties-only` | A `style` attribute sets only custom properties |
| `style-no-primitive-tokens` | No `var(--space-*)` or `var(--text-*)` in templates (use the roles) |
| `style-no-unknown-tokens` | A custom property that a template reads is a token of `tokens.css` or is set in the same template (catches typos and removed tokens). Coupling to a parent is allowed only with a disable comment that gives the reason |
| `style-no-palette-colors` | No palette colors in templates: the groups with `palette: true` in `config/design_system.yml` |
| `style-typography-roles` | `font-size`, `line-height`, and `font-weight` in scoped CSS use tokens, not literals or `--text-*` |
| `erb-no-capture` | No `capture` in templates |
| `erb-no-comments` | No ERB or HTML comments; strict locals and `herb:` directives stay (AGENTS.md, Code style) |

The built-in rules `erb-strict-locals-required` and `actionview-strict-locals-first-line` are also on, with all the `a11y-*` rules, `html-no-title-attribute`, `html-navigation-has-label`, `html-no-block-inside-inline`, and `html-no-event-handler-attributes`. These built-in rules stay off:

- `html-no-style-attributes`: `style="--var: ..."` is the variant pattern of this guide, and `style-attribute-custom-properties-only` checks it.
- `html-no-style-elements`: `<style scoped>` is how templates keep their styles.
- `html-no-inline-script-elements`: an inline script that must run before the page draws is allowed.
- `erb-no-silent-statement`: local variables in templates are fine.
- `actionview-strict-locals-partial-only`: Lookbook preview templates declare locals too.

`.herb.yml` excludes some files from the style rules: the Design System pages of Lookbook show the primitives and the palette, and the customizable components keep their own colors and values. An optional component that keeps its own values turns rules off for the file: `<%# herb:disable style-no-literal-values all %>`.

herb-lint does not check the global stylesheets: `lookbook/spec/design_system_spec.rb` checks that they use the primitives only in `tokens.css`.

`herb-scoped-style-no-unused-selector` does not see an attribute selector on an attribute whose value is ERB (`&[aria-current]`, `&[data-next="paper"]`). Wrap it in `:is()`: `&:is([aria-current="page"])`.
