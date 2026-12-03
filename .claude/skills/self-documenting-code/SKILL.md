---
name: self-documenting-code
description: Write, refactor, and review code in this app without comments, as idiomatic Ruby and self-documenting ERB, JavaScript, CSS, YAML, and shell. Use when you write or change any code here, when a check reports SFRuby/NoComments, erb-no-comments, or script/no-comments.mjs, when you want to explain code, and when you review a diff. Triggers on "comment", "explain this code", "why is this here", "self-documenting", "idiomatic Ruby", "naming", "magic number", "rename", "readable".
allowed-tools:
  - Grep
  - Glob
  - Read
---

# Self-documenting code

The code in this app has no comments. Names, structure, and specs carry what a comment would say. Ruby is good at this: a scope, a predicate method, an endless method, or a named lambda reads as a sentence.

## The rule

Do not write a comment in Ruby, ERB, JavaScript, CSS, YAML, shell scripts, Dockerfiles, or static HTML. Do not keep commented-out code: git has it.

Three checks enforce the rule:

| Files | Check |
|---|---|
| Ruby | `SFRuby/NoComments` in RuboCop (`.rubocop/cops/no_comments.rb`) |
| ERB | the `erb-no-comments` herb-lint rule (`.herb/rules/erb-no-comments.mjs`) |
| JavaScript, CSS, YAML, shell, Dockerfiles, HTML | `bin/bun script/no-comments.mjs` |

Do not disable a check to keep a comment. Change the code until the comment has nothing left to say.

## Directives stay

A tool reads these. They are configuration, and the checks accept them:

| Directive | Read by |
|---|---|
| `#!/usr/bin/env ruby` on line 1 | the shell |
| `# frozen_string_literal: true` and other magic comments | Ruby |
| `# rubocop:disable Cop/Name` | RuboCop |
| `# @!group`, `# @!endgroup`, `# @label`, `# @hidden`, `# @param` in previews | Lookbook |
| `# @8.0.23` after a `pin` | `bin/importmap` |
| `<%# locals: (...) -%>`, `<%# herb:disable ... %>`, `<%# herb:slots ... %>` | Rails, Herb |
| `/* --color-brand */` after a value in `email.css` | the `email-css-stylesheet` rule |
| `# syntax=` and `# check=` at the top of a Dockerfile | BuildKit |

`.kamal/secrets` is not checked: a permission rule keeps agents out of it.

## Where the knowledge goes

Before you delete a comment, find out what it knows. Then put that knowledge in the right place:

| The comment says | Put it in | Example from this app |
|---|---|---|
| What the code does | A name: a method, a scope, a variable, a constant | `Conference.upcoming` uses `not_over(today)` and `latest` |
| What a value means | A constant or a name with the unit | `SOLID_AFTER_SCROLL_PX`, `magic_link_ttl_minutes` |
| What a block is for | An extracted method with that name | `before_action :share_herb_regions_across_group_scenarios` |
| What a lambda is for | A named local variable | `served_by_omniauth_middleware = ->(_env) { ... }` |
| A rule that a future change could break | A spec whose description states the rule | `it "puts the placement in utm_source, the one UTM that Luma keeps for each registration"` |
| A rule about the data | A validation, the Rails one when it exists | `validates :ends_on, comparison: {greater_than_or_equal_to: :starts_on}` |
| The source of an algorithm or data | A spec description, or constants named after the source's terms | `Oklch::LMS_FROM_LINEAR_SRGB`, the spec cites bottosson.github.io |
| A workaround for a bug elsewhere | A name that states the constraint, and the link in the commit message | `ARG BOOTSNAP_JOBS_SAFE_UNDER_QEMU=1` |
| Why we chose this, and what we tried | The commit message | |
| How several parts work together | `AGENTS.md`, `STYLE.md`, or `docs/` | the Turbo and Herb runtime notes in STYLE.md |
| A task for later | `docs/port-plan.md` or an issue | |
| A section header in a long file | Blank lines between groups, or a split into files | the token groups in `tokens.css` |

## Recipes

### A comment over a query: a scope and a name

```ruby
# Before
# The conference that the site sells: the next one to end, or the last one when none is ahead
def self.upcoming(today = Date.current) = where(ends_on: today..).order(:starts_on).first || order(:starts_on).last

# After
scope :not_over, ->(today = Date.current) { where(ends_on: today..) }

def self.upcoming(today = Date.current) = not_over(today).order(:starts_on).first || latest

def self.latest = order(:starts_on).last
```

### A custom validation: the Rails validator

```ruby
# Before
validate :ends_after_start

def ends_after_start
  errors.add(:ends_on, :before_start) if starts_on && ends_on && ends_on < starts_on
end

# After
validates :ends_on, comparison: {greater_than_or_equal_to: :starts_on, message: :before_start},
  allow_nil: true, if: :starts_on?
```

### Magic numbers: constants named after what they are

```ruby
# Before
l = Math.cbrt(0.4122214708 * r + 0.5363325363 * g + 0.0514459929 * b)

# After
LMS_FROM_LINEAR_SRGB = [[0.4122214708, 0.5363325363, 0.0514459929], ...].freeze

lms = multiply(LMS_FROM_LINEAR_SRGB, linear_rgb).map { Math.cbrt(it) }
```

### Units: in the name

`magic_link_ttl: 60` needed "in minutes" next to it. `magic_link_ttl_minutes: 60` does not.

### Event listeners: named handlers

```js
// Before: a comment over an anonymous listener
document.addEventListener("turbo:visit", (event) => { ... })

// After
function skipViewTransitionOnPageRefresh(event) { ... }

document.addEventListener("turbo:visit", skipViewTransitionOnPageRefresh)
```

### A "why" in ERB or CSS

A partial explains itself with its name and its strict locals. A rule that a template must follow goes to STYLE.md. A herb-lint exception is a `herb:disable` directive, and STYLE.md says when to use one.

## Idiomatic Ruby

- Follow the Rails convention before you write code: `scope`, `normalizes`, the built-in validators, `delegate`, `enum`, `find_or_create_by`, attribute defaults.
- Write a method with one expression as an endless method: `def ssl? = port == 443`.
- End a predicate with `?`. Name a method that changes state or raises with `!`.
- Use `it` in a block with one parameter.
- Use keyword arguments when a caller passes more than one value or a flag.
- Use `Data.define` for a value object.
- Return early with a guard clause instead of nesting.
- Write full words: `css_number`, not `fmt`.
- Keep a method short enough that its name is a summary of it. When you want a comment inside a method, extract the part under the comment and name it.

## Review

When you review a diff:

1. Run the three checks.
2. For each name in the diff, ask: does a reader know what it is and what unit it has, without the surrounding code?
3. For each deleted comment, find where its knowledge went. If it went nowhere and a future change could break the rule it stated, ask for a spec or a name.
4. Look for code that a Rails convention replaces.
5. Report each finding with the file, the line, and the replacement code.
