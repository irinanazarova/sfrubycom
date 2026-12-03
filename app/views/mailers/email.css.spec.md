# email.css spec

`email.css` is the stylesheet of all emails. AI agents maintain it. Follow this spec when you change `email.css` or a mailer template, and when you create `email.css` again from nothing.

## How emails get the styles

1. `email.css` is in `app/views/mailers/`, not in `app/assets/`: the app layout links every stylesheet in `app/assets` (`stylesheet_link_tag :app`), and emails need other CSS.
2. The mailer layout (`app/views/layouts/mailer.html.erb`) puts the file into a `<style>` block.
3. At delivery, Premailer (premailer-rails) moves each rule into the `style` attributes of the matching elements, and removes the `class` and `id` attributes (`config/initializers/premailer.rb`).

`spec/mailers/application_mailer_spec.rb` checks that the styles reach the email. There is no build step: the file goes into emails as it is.

## Rules for email.css

1. **Plain CSS for email clients.** Use only rules that Premailer can inline:
   - No `@media`, `@import`, `@layer`, `@supports`, or other at-rules.
   - No nesting.
   - No pseudo-classes that depend on state (`:hover`, `:focus`, `:active`, `:visited`) and no pseudo-elements. Structural pseudo-classes (`:not(:first-child)`) are allowed.
   - No `var()`, `calc()`, `light-dark()`, `color-mix()`, `oklch()`, `lab()`, `lch()`.
   - No logical properties (`padding-inline`, `margin-block`). Use `left`, `right`, `top`, `bottom`.
   - No `!important`.
2. **Units.** Use `px`. The check converts `rem` to `px` (1rem = 16px), so `rem` also passes, but emails read better in `px`.
3. **Tokens.** The values come from the design tokens of the app (`app/assets/stylesheets/theme.css` and `tokens.css`), in the light mode. A declaration that takes a value from a token names the token in a comment after the value, on the same line. Name one token for each value, in the same order:

   ```css
   .button {
     padding: 8px 16px; /* --space-2 --space-4 */
     background-color: #005a5b; /* --color-brand */
   }
   ```

   The value is the resolved token: colors as hex, lengths in `px`, a font list as it is.
4. **Colors.** Every color comes from a token, except `#000000`, `#ffffff`, and `transparent`. A token with a relative color or an alpha (`--color-ring`) has no plain value: do not use it.
5. **Other values.** A value that has no token (`0`, `auto`, `font-weight: 700`, `display`, `text-align`) needs no comment.
6. **No unused classes.** Every class in `email.css` must be used by a mailer template. Remove a class when no template uses it.
7. **Order.** Keep two sections: Elements and Components. Name a component after its role (`.button`, `.heading`, `.muted`).

## Rules for mailer templates

The mailer templates are `app/views/layouts/mailer.html.erb` and every `*.html.erb` in `app/views/mailers`.

1. Use only classes that `email.css` defines.
2. Write class names as literal text: in an HTML `class` attribute, or in the `class:` option of a Rails helper (`class: "button"`). Do not build class names with ERB or Ruby (no interpolation, variables, or arrays).
3. Use Rails helpers and plain HTML. Do not render app partials: their scoped styles and tokens do not work in emails.
4. A template sets `content_for :title` and `content_for :content`; the layout adds the app name, the heading, and the frame.
5. Put a button in a centered paragraph of its own:

   ```erb
   <p class="text-center">
     <%= link_to t(".link"), url, class: "button" %>
   </p>
   ```

## Add a style

1. Find the token for the style in `tokens.css` (a color, a text size, a space).
2. Add the class to the template, and the rule to `email.css` with the resolved values and the token comments.
3. Run the check.

## Check

```sh
bin/bun herb-lint app/views/layouts/mailer.html.erb app/views/mailers
```

Two Herb rules do the check (`.herb/rules/`, shared code in `.herb/lib/email_css.mjs`):

- `email-css-classes` (on each mailer template): the template rules 1, 2, 3, and 5.
- `email-css-stylesheet` (on the mailer layout): the email.css rules 1, 3, 4, and 6. It resolves the tokens from `theme.css` and `tokens.css` (`var()`, `calc()`, `light-dark()` → the light value, OKLCH → hex, `rem` → `px`) and compares the values.

When the theme changes (a brand hue, the density), the check fails on the old values in `email.css`. Update `email.css` with the values that the error messages give.

## Create email.css again

1. Collect the classes of all mailer templates.
2. For each class, write the rule with the resolved token values and the token comments.
3. Add the element rules (`a`, `p`).
4. Run the check until it passes.
5. Compare the email previews in Lookbook (`/dev/lookbook`, the Mailers folder) with the emails before the change.
