const TIME = String.raw`(?:\d{1,2}:)?\d{1,3}:[0-5]\d`
const TIMESTAMP_LINE = new RegExp(String.raw`^[^\w]*(${TIME})(?:\s*[-–—]\s*${TIME})?\s*[-–—:|.]*\s*(.+)$`)
const NAME_WORD = String.raw`\p{Lu}[\p{L}'’.-]*`
const NAME = String.raw`${NAME_WORD}(?: (?:the|de|la|van|von|der|${NAME_WORD})){0,3}`
const PLAIN_NAME = String.raw`\p{Lu}\p{Ll}[\p{L}'’-]*(?: \p{Lu}\p{Ll}[\p{L}'’-]*){1,2}`
const CREDIT = String.raw`${NAME}\s*\([^()]+\)`
const CREDITS = String.raw`${CREDIT}(?:(?:, | and | & )${CREDIT})*`
const TITLE_SEPARATOR = String.raw`\s*[:,.–—-]\s*`

const SPEAKERS_FIRST = new RegExp(String.raw`^(${CREDITS})(?:${TITLE_SEPARATOR}|\s+)(.+)$`, "u")
const SPEAKERS_LAST = new RegExp(String.raw`^(.+?)(?:${TITLE_SEPARATOR}|\s+(?:from|by)\s+)(${CREDITS})$`, "u")
const PLAIN_NAME_FIRST = new RegExp(String.raw`^(${PLAIN_NAME})(?:: |\. | [-–—] )(.+)$`, "u")
const CREDIT_INSIDE = new RegExp(String.raw`(${PLAIN_NAME}\s*\([^()]+\))`, "u")
const SLIDES_LINK = /[.\s]*(?:Slides|Tickets):\s*https?:\S+\s*$/i
const LOWERCASE_WORD_FIRST = /^\p{Ll}[\p{L}'’]*(?:\s|$)/u
const QUOTED = /^["“](.+)["”]\.?$/
const CREDIT_SEPARATOR = /\s*(?:,|&|\band\b)\s*(?!(?:[^()]|\([^()]*\))*\))/
const NAME_WITH_COMPANY = /^(.+?\S)\s*\(([^()]*(?:\([^()]*\)[^()]*)*)\)$/

export function secondsOf(time) {
  if (!new RegExp(`^${TIME}$`).test(time.trim())) return null

  return time.trim().split(":").reduce((total, part) => total * 60 + Number(part), 0)
}

export function timeOf(second) {
  const [hours, minutes, seconds] = [Math.floor(second / 3600), Math.floor(second / 60) % 60, Math.floor(second) % 60]
  const padded = (number) => String(number).padStart(2, "0")
  return hours > 0 ? `${hours}:${padded(minutes)}:${padded(seconds)}` : `${minutes}:${padded(seconds)}`
}

export function creditsIn(speakers) {
  return speakers.split(CREDIT_SEPARATOR).filter(Boolean).map((credit) => {
    const [, name, company] = credit.match(NAME_WITH_COMPANY) ?? [null, credit, null]
    return { name: name.trim(), company: company?.trim() || null }
  })
}

export function talksIn(description, { creditFor = () => null } = {}) {
  return description.split("\n").flatMap((line) => {
    const [, time, text] = line.match(TIMESTAMP_LINE) ?? []
    return time ? [{ start: timeOf(secondsOf(time)), ...titleAndSpeakers(text.replace(SLIDES_LINK, "").trim(), creditFor) }] : []
  })
}

function titleAndSpeakers(text, creditFor) {
  const first = text.match(SPEAKERS_FIRST)
  if (first) return { title: tidyTitle(first[2]), speakers: tidyCredits(first[1]) }

  const plain = text.match(PLAIN_NAME_FIRST)
  if (plain) return { title: tidyTitle(plain[2]), speakers: plain[1] }

  const last = text.match(SPEAKERS_LAST)
  if (last) return { title: tidyTitle(last[1]), speakers: tidyCredits(last[2]) }

  const [, name, title] = text.match(/^([^:]+): (.+)$/) ?? []
  const knownCredit = name && creditFor(name)
  if (knownCredit) return { title: tidyTitle(title), speakers: knownCredit }

  return { title: tidyTitle(text), speakers: tidyCredits(text.match(CREDIT_INSIDE)?.[1] ?? "") }
}

function tidyTitle(title) {
  const unquoted = title.trim().replace(QUOTED, "$1")
  const finished = unquoted.replace(/(?<!\.)\.$/, "")
  return LOWERCASE_WORD_FIRST.test(finished) ? finished.charAt(0).toUpperCase() + finished.slice(1) : finished
}

function tidyCredits(credits) {
  return credits.replace(/\s*\(\s*/g, " (").replace(/\)\s*(?:,| and | &)\s*/g, "), ").replace(/^Dr\.? /, "")
}
