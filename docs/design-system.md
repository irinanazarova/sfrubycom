# Design system

This document is for designers and for developers. It explains how the design system is made and how to change it. It has more about text and space, the roles that templates must use.

The design system lives in four files, and each file has one job:

| File | What it has |
|---|---|
| `app/assets/stylesheets/theme.css` | The knobs of the brand: hues, brand and page colors, fonts, density (`--theme-space`), corners (`--theme-radius`) |
| `app/assets/stylesheets/tokens.css` | Every token, made from the knobs: colors, text, spaces, sizes, layout, effects |
| `app/assets/stylesheets/typography.css` | The text classes (`.text-*`), made from the text role tokens |
| `config/design_system.yml` | What each token and each text class is for, in the groups of the Lookbook pages |

Lookbook (`/dev/lookbook`) has a **Design System** section with one page for each part: Typography, Spacing, Colors, Sizes, Radius, Layout, and Effects. Each page says where its tokens come from, and each card shows a sample, the token, its value, its purpose, and the places that use it. Use the "theme" option for dark mode and the "viewport" option for the phone width.

`lookbook/spec/design_system_spec.rb` (run by `bin/rails lookbook:spec`) checks that the files agree: `config/design_system.yml` lists every token of `tokens.css` once, each with a purpose (except the scales). The rules for templates are in [STYLE.md](../STYLE.md).

## The scale and the roles

The tokens have two levels:

1. **Primitives:** the scale. `--space-N` is N × `--theme-space` (0.25rem by default: `--space-4` = 1rem). `--text-xs` … `--text-4xl` are the text sizes, each with a line height (`--text-sm-leading`). Only `tokens.css` uses them.
2. **Roles:** a name for the purpose of a value (`--gap-inline`: the space between an avatar and a name). Templates use only roles. Two roles can have the same value now and different values later.

To change the design, change the step of a role, not the templates.

## How to ask for a change

| You want to | Do this |
|---|---|
| Change a value everywhere (all section titles, all card paddings) | Change the step of the role in `tokens.css` |
| Change one place | Find the role that the place uses (Lookbook lists the templates of each role). If the place has a different purpose, add a new role |
| Add a role or any token | Add the token to `tokens.css` (or the class and its tokens to `typography.css` and `tokens.css`) and its purpose to its group in `config/design_system.yml`. Lookbook shows it automatically |

## Typography

A text role is a class (`.text-section-title`) that sets the size, the line height, and the weight. It does not set the color. Each class reads only its role tokens: `--font-<role>-size`, `--font-<role>-leading`, `--font-<role>-weight` (and `-wide` versions for a change from 40rem). A component can use the role tokens directly in its CSS, for example to change only the size at a breakpoint.

Weights: `--font-weight-regular` (400), `--font-weight-medium` (500), `--font-weight-semibold` (600), `--font-weight-bold` (700). Use them for a one-off emphasis (an FAQ question in bold).

Not roles: icon sizes (`--icon-sm`, `--icon-md`, `--icon-lg`) and the letter of an avatar are sizes of a component, not text styles.

## Spacing

A spacing role is a token with a prefix that says the kind of space:

| Prefix | For |
|---|---|
| `--gap-*` | The space between items (`gap`, and margins between stacked items) |
| `--padding-*` | The inside of a box |
| `--indent-*` | An indent |
| `--offset-*` | The position of a floating or overlapping element |
| `--overlap-*` | How much items overlap |

Each role is one step of the scale (`--gap-inline: var(--space-2)`).

A space that follows other sizes is made from them, not a role of its own. For example, the footer of a reply lines up with the text after the avatar: its indent is the avatar size plus `--gap-inline`.

Small sizes from the spacing scale that are not spaces: `--ring-indicator-width` (the ring around an indicator dot), `--arrow-size` (the arrow of a popover), `--fade-height` (the fade at the end of a cut text), `--chevron-size` (the arrow of a select).

## Layout patterns

Global classes for layouts that many templates repeat:

| Class | Where | What it does |
|---|---|---|
| `.page` | `base.css` | The root of a page: a column of sections with `--gap-page`, centered, with `--padding-page-block`. The page sets its own width (`max-width`) |
| `.form` | `forms.css` | A column of fields with `--gap-form` |
| `.field` | `forms.css` | A label, an input, and a hint with `--gap-field` |
| `.form-actions` | `forms.css` | The buttons of a form, at its end, with `--gap-actions` |

## Decisions

These decisions changed some values when the roles were introduced. A designer can change them.

1. All pages use `.page`: the question and the sign-in pages had a gap of 6, and the sign-in pages a padding of 12; now all have 8.
2. Page titles have one style: `--text-2xl` on a phone, `--text-4xl` from 40rem (the about, profile, person, and sign-in pages had other sizes).
3. Section titles have one style, `--text-lg` semibold (the about headings and "Answers" were larger and bold).
4. The editors of replies and comments have the same gap (`--gap-card`).
5. Short lists have the same gap (`--gap-list-compact`): the FAQ, the accounts, and the flash messages had a gap of 2.
6. Labels are medium (500): some (the notifications title, the question link of a reply preview, the "New replies" banner) were semibold.
7. The profile heading, the account rows, and the comments bar use `--gap-row` (3); they had 4.
