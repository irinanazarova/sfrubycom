import { execFileSync } from "node:child_process"
import fs from "node:fs"
import { parse as parseJavaScript } from "acorn"
import postcss from "postcss"
import { Lexer } from "yaml"

const MESSAGE = "say it in code: a name, a function, a constant, or a test (.claude/skills/self-documenting-code)"
const SKIPPED = /^(vendor|node_modules|\.claude|log|tmp|storage|public\/assets|public\/rubyconfth|spec\/fixtures\/astro)\//
const TOKEN_ANNOTATION = /^\s*(--[\w-]+\s*)+$/
const YAML_MARKERS = /^[\x02\x18\x1f﻿]$/
const DOCKERFILE_DIRECTIVE = /^# (syntax|check)=/
const THIS_IS_RUBY_MARKER = /^# --- this_is_ruby: (begin|end) ---$/
const LOOKS_LIKE_RUBY = /\.(rb|rake|erb)$|^(Gemfile|Rakefile|config\.ru)$/

function lineAt(source, offset) {
  return source.slice(0, offset).split("\n").length
}

function javaScriptComments(source) {
  const lines = []
  parseJavaScript(source, {
    ecmaVersion: "latest",
    sourceType: "module",
    allowHashBang: true,
    onComment: (_block, _text, start) => lines.push(lineAt(source, start))
  })
  return lines
}

function cssComments(source) {
  const lines = []
  postcss.parse(source).walkComments((comment) => {
    if (!TOKEN_ANNOTATION.test(comment.text)) lines.push(comment.source.start.line)
  })
  return lines
}

function yamlComments(source) {
  const lines = []
  let offset = 0
  for (const token of new Lexer().lex(source)) {
    if (YAML_MARKERS.test(token)) continue
    if (token.startsWith("#")) lines.push(lineAt(source, offset))
    offset += token.length
  }
  return lines
}

function hashComments(source) {
  const lines = source.split("\n")
  const headerEnd = lines.findIndex((line) => !DOCKERFILE_DIRECTIVE.test(line))
  return lines.flatMap((line, index) => {
    const shebang = index === 0 && line.startsWith("#!")
    const dockerfileDirective = index < headerEnd && DOCKERFILE_DIRECTIVE.test(line)
    const toolMarker = THIS_IS_RUBY_MARKER.test(line)
    return /^\s*#/.test(line) && !shebang && !dockerfileDirective && !toolMarker ? [index + 1] : []
  })
}

function htmlComments(source) {
  return [...source.matchAll(/<!--/g)].map((match) => lineAt(source, match.index))
}

function commentsOf(file, source) {
  if (/\.m?js$/.test(file)) return javaScriptComments(source)
  if (/\.css$/.test(file)) return cssComments(source)
  if (/\.ya?ml$/.test(file)) return yamlComments(source)
  if (/\.html$/.test(file)) return htmlComments(source)
  if (/(^|\/)(Dockerfile|Aptfile|\.gitignore|\.dockerignore|\.gitattributes|robots\.txt)$/.test(file)) return hashComments(source)
  if (/^(bin|\.dockerdev)\/[^.]+$/.test(file)) return hashComments(source)
  return []
}

const files = process.argv.length > 2
  ? process.argv.slice(2)
  : execFileSync("git", ["ls-files"], { encoding: "utf8" }).split("\n").filter(Boolean)

const offenses = files
  .filter((file) => !SKIPPED.test(file) && !LOOKS_LIKE_RUBY.test(file) && file !== ".kamal/secrets" && fs.existsSync(file))
  .flatMap((file) => commentsOf(file, fs.readFileSync(file, "utf8")).map((line) => `${file}:${line}: ${MESSAGE}`))

for (const offense of offenses) console.error(offense)
process.exit(offenses.length > 0 ? 1 : 0)
