// Single source of truth for the Markdown twins of our main pages, for /llms.txt
// and for /llms-full.txt. Consumed by src/pages/[page].md.ts (static .md
// endpoints), src/pages/llms.txt.ts, src/pages/llms-full.txt.ts, and (at request
// time) the Netlify edge function that content-negotiates text/markdown.
//
// Everything is generated from the same data files the .astro pages render, so
// the Markdown stays in sync with the site as the schedule, tickets, jobs,
// startups, news and meetups change. Which routes have a twin is decided in
// src/lib/markdown-twins.js; this file only knows how to render each one.

import { TWINS } from "./markdown-twins.js";
import { getSortedJobs } from "../data/jobs.js";
import { getStartup, getAllStartups } from "../data/startups.js";
import { getSponsor } from "../data/sponsors.js";
import { getSpeaker } from "../data/speakers.js";
import { talks } from "../data/talks.js";
import {
  getAllMeetupRecordings,
  getLatestMeetupRecordings,
} from "../data/meetup-recordings.js";
import { getAllHosts } from "../data/hosts.js";
import {
  conferenceSpeakers,
  cfpNameAliases,
  ticketLink,
} from "../data/conference-2026.js";
import {
  CONFERENCE_2027,
  EARLY_BIRD_2027,
  ticketLink2027,
} from "../data/conference-2027.js";
import {
  sponsorTiers2027,
  program2026Highlights,
  youtubeUrl as highlightUrl,
  teams2026,
  whySponsor2027,
  format2027,
  sponsorFaq2027,
  prospectus2027,
  SPONSOR_CONTACT_2027,
} from "../data/sponsor-tiers-2027.js";
import {
  videoFor2026,
  openingVideos2026,
  minutes,
} from "../data/videos-2026.js";
import {
  AUDIENCES,
  days,
  formatTime,
  formatRange,
} from "../data/schedule-2026.js";
import { buildProfiles } from "../utils/speakerProfiles.js";
import { speakerKey } from "../utils/cfpTalks.js";
import {
  conference2026SponsorTiers,
  sponsors as sponsors2025,
} from "../data/sponsors.js";
import {
  sponsorTiers2026,
  sponsorStats2026,
  whySponsor2026,
  SPONSOR_CONTACT,
} from "../data/sponsor-tiers-2026.js";
import { emailSubject, emailBody } from "../data/manager-email-2026.js";
import {
  SCHOLARSHIP_APPLICATION_URL,
  SCHOLARSHIP_EMAIL,
  DEADLINE_DISPLAY,
  FAQ_ITEMS,
} from "../data/scholarship-2026.js";
import cfpTalks from "../content/cfp-talks.json";
import crew from "../content/crew-2026.json";
import news from "../content/news.json";
import { getAllUpcoming } from "../data/meetups.js";
import {
  places as lunchPlaces,
  afterTalks,
  SLACK_CHANNEL,
  SOURCE_NOTE as LUNCH_NOTE,
  MAP_CREDIT,
} from "../data/lunch-2026.js";
import { displayName, guests, organizers } from "../data/attending.js";

export const SITE = "https://sfruby.com";
const LUMA_CALENDAR = "https://lu.ma/sfruby";
const SLACK_INVITE =
  "https://join.slack.com/t/sf-ruby/shared_invite/zt-3mi22dwb9-MGN_s0j_jNrt7hb4rvqkHg";
const NEWSLETTER = "https://sfruby.substack.com/";
const CONTACT_EMAIL = "conference@sfruby.com";

// Strip the light HTML that sometimes appears in prose fields (<br>, <a>, entities).
function plain(text) {
  if (!text) return "";
  return String(text)
    .replace(/<br\s*\/?>/gi, " ")
    .replace(/<[^>]+>/g, "")
    .replace(/&nbsp;/g, " ")
    .replace(/&amp;/g, "&")
    .replace(/\s+/g, " ")
    .trim();
}

function fmtDate(iso) {
  if (!iso) return "";
  const d = new Date(iso + (iso.length === 10 ? "T00:00:00Z" : ""));
  if (Number.isNaN(d.getTime())) return iso;
  return d.toLocaleDateString("en-US", {
    year: "numeric",
    month: "long",
    day: "numeric",
    timeZone: "UTC",
  });
}

// Speaker-written prose (CFP abstracts and bios) keeps its paragraphs: the
// same split SpeakerProfile renders, as blank-line separated Markdown.
const prose = (text) =>
  String(text ?? "")
    .replace(/\r\n/g, "\n")
    .split(/\n{2,}/)
    .map((p) => plain(p))
    .filter(Boolean)
    .join("\n\n");

// "Tuesday, November 10, 2026" for a schedule day.
const fmtDay = (day) => `${day.weekday}, ${fmtDate(day.date)}`;

// Upcoming events from the Luma snapshot, the set the /meetup page renders
// (the fetch script already drops events that have ended). The conference is
// in the same feed under its own type and has the whole homepage twin to
// itself. Dates are formatted in the event's timezone, as UpcomingMeetups does.
function eventWhen(m) {
  if (!m.startAt) return fmtDate(m.date);
  const d = new Date(m.startAt);
  if (Number.isNaN(d.getTime())) return fmtDate(m.date);
  const tz = m.timezone || "America/Los_Angeles";
  const day = new Intl.DateTimeFormat("en-US", {
    timeZone: tz,
    weekday: "long",
    month: "long",
    day: "numeric",
    year: "numeric",
  }).format(d);
  const time = new Intl.DateTimeFormat("en-US", {
    timeZone: tz,
    hour: "numeric",
    minute: "2-digit",
  })
    .format(d)
    .toLowerCase();
  return `${day}, ${time}`;
}

function upcomingMeetupLines() {
  return getAllUpcoming()
    .filter((m) => m.type !== "conference")
    .map(
      (m) =>
        `- **${plain(m.title)}**: ${eventWhen(m)} at ${m.location || m.venue}. [RSVP](${m.lumaUrl})`,
    );
}

function upcomingMeetupsSection() {
  const next = upcomingMeetupLines();
  return next.length
    ? next.join("\n")
    : `No meetup is on the calendar yet. Dates appear on [Luma](${LUMA_CALENDAR}).`;
}

// --- Conference 2026 (/2026) -----------------------------------------------
// The same merge the speaker cards render, keyed by speaker. The schedule and
// the speaker list below it both read titles from here, so the twin cannot
// name a talk two ways in one file.
function profilesByKey() {
  const { profiles } = buildProfiles(
    cfpTalks,
    conferenceSpeakers,
    cfpNameAliases,
  );
  return new Map(profiles.map((p) => [p.key, p]));
}

function scheduleSection() {
  const byKey = profilesByKey();
  const label = (b) =>
    b.kind === "keynote"
      ? "Keynote, everyone"
      : (AUDIENCES[b.audience]?.label ?? "");
  return days
    .map((d) => {
      const head = `### Day ${d.n}: ${d.theme}
${fmtDay(d)}. ${d.tagline}`;
      const links = (d.links ?? [])
        .map((l) => `- ${l.label}: ${l.href}`)
        .join("\n");
      if (!d.blocks.length) return `${head}\n${links}`;
      const blocks = d.blocks
        .map((b) => {
          if (b.kind === "doors") return `- ${formatTime(b.start)}: Doors open`;
          if (b.kind === "welcome")
            return `- ${formatTime(b.start)}: Welcome words, ${b.host}`;
          if (b.kind === "break" || b.kind === "lunch") {
            const extra = b.extra
              ? `\n  - **${b.extra.title}**, ${b.extra.where}. ${b.extra.note}`
              : "";
            return `- ${formatTime(b.start)}: ${b.kind === "lunch" ? "Lunch" : "Break"}${extra}`;
          }
          if (b.kind === "event") {
            return `- ${formatRange(b.start, b.end)}: **${b.title}**, ${b.where}. ${b.note} RSVP: ${b.href}`;
          }
          const sessions = b.sessions
            .map((s) => {
              const at = s.start ? `${formatTime(s.start)}: ` : "";
              if (s.tba) return `  - ${at}To be announced`;
              const key = speakerKey(s.speaker);
              const title = byKey.get(key)?.title || s.title;
              const video = videoFor2026(key);
              const watch = video ? `. Video: ${youtubeUrl(video.youtubeId)}` : "";
              return `  - ${at}**${title}**, ${s.speaker} (${s.org})${watch}`;
            })
            .join("\n");
          const group = b.group
            ? `\n  - Meanwhile, ${AUDIENCES[b.group.audience]?.label}: conversation group "${b.group.title}"${
                b.group.hosts
                  ? `, with ${b.group.hosts.join(" and ")}`
                  : b.group.hostTbc
                    ? ", host to be confirmed"
                    : ""
              }`
            : "";
          return `- ${formatRange(b.start, b.end)}, ${label(b)}\n${sessions}${group}`;
        })
        .join("\n");
      return `${head}\n\n${blocks}${links ? `\n\n${links}` : ""}`;
    })
    .join("\n\n");
}

const youtubeUrl = (id) => `https://youtu.be/${id}`;

// Every published 2026 video in the order it ran on stage, as list lines.
// Shared by the homepage twin and the videos twin.
function videos2026Lines() {
  const byKey = profilesByKey();
  const lines = [];
  for (const d of days) {
    for (const o of openingVideos2026.filter((v) => v.day === d.n))
      lines.push(
        `- Day ${d.n}: **${o.title}**, ${o.speaker} (${o.org}), ${minutes(o.seconds)}. ${youtubeUrl(o.youtubeId)}`,
      );
    for (const b of d.blocks)
      for (const s of b.sessions ?? []) {
        if (s.tba) continue;
        const key = speakerKey(s.speaker);
        const video = videoFor2026(key);
        const p = byKey.get(key);
        if (!video || !p) continue;
        const kind = b.kind === "keynote" ? "keynote, " : "";
        lines.push(
          `- Day ${d.n}: **${p.title}**, ${p.name} (${kind}${p.orgs?.[0]?.name ?? s.org}), ${minutes(video.seconds)}. ${youtubeUrl(video.youtubeId)}`,
        );
      }
  }
  return lines;
}

// Speakers in schedule order, then anyone on the roster the schedule has not
// placed yet. Each entry is the same merge the speaker cards render.
function speakersSection() {
  const byKey = profilesByKey();
  const ordered = [];
  const seen = new Set();
  const push = (p) => {
    if (p && !seen.has(p.key)) {
      seen.add(p.key);
      ordered.push(p);
    }
  };
  for (const d of days)
    for (const b of d.blocks)
      for (const s of b.sessions ?? [])
        if (!s.tba) push(byKey.get(speakerKey(s.speaker)));
  for (const p of byKey.values()) push(p);

  return ordered
    .map((p) => {
      const orgs = (p.orgs ?? [])
        .map((o) => (o.url ? `[${o.name}](${o.url})` : o.name))
        .join(", ");
      const meta = [orgs, p.role].filter(Boolean).join(". ");
      const socials = (p.socials ?? []).map((l) => l.href).join(", ");
      return [
        `### ${p.name}${p.keynote ? " (keynote)" : ""}`,
        meta,
        p.title ? `Talk: **${p.title}**` : "",
        videoFor2026(p.key)
          ? `Video: ${youtubeUrl(videoFor2026(p.key).youtubeId)} (${minutes(videoFor2026(p.key).seconds)})`
          : "",
        p.abstract ? prose(p.abstract) : "",
        p.bio ? prose(p.bio) : "",
        socials ? `Links: ${socials}` : "",
      ]
        .filter(Boolean)
        .join("\n\n");
    })
    .join("\n\n");
}

const sponsorsSection = () =>
  conference2026SponsorTiers
    .map(
      (t) =>
        `- **${t.tier}**: ${t.sponsors.map((s) => `[${s.name}](${s.url})`).join(", ")}`,
    )
    .join("\n");

const attendingSection = () => {
  const names = guests.map((c) => displayName(c.name));
  if (!names.length) return "";
  const org = organizers.length
    ? `\n\nOrganizers: ${organizers.map((c) => c.name).join(", ")}`
    : "";
  return `Companies with two or more ticket holders, volunteers included.\n\n${names.join(" · ")}${org}`;
};

const crewSection = () =>
  [...(crew.organizers ?? []), ...(crew.volunteers ?? [])]
    .map((p) => p.name)
    .sort((a, b) => a.localeCompare(b))
    .join(" · ");

// The homepage: 2027 tickets and sponsorships, the 2026 recap, the meetup.
export function homeMarkdown() {
  const tiers = sponsorTiers2027
    .map((t) => `- **${t.name}**: ${t.price ?? t.priceLabel}. ${t.description}`)
    .join("\n");
  return `# San Francisco Ruby Conference 2027

> ${CONFERENCE_2027.date} at SFJAZZ Center, San Francisco, the same venue as 2026. Year three of the conference, organized by [Evil Martians](https://evilmartians.com) and SF Ruby (${SITE}), the community for Ruby developers and founders in San Francisco.

The program and speakers are not announced yet.

## Tickets

${EARLY_BIRD_2027.name}: $${EARLY_BIRD_2027.price} until ${EARLY_BIRD_2027.closes}, 2027.

Buy on Luma: ${ticketLink2027("index-md")}

## Sponsor 2027

A sponsorship starts the day you sign: your open Ruby roles go on the SF Ruby jobs board, and in September your engineers and recruiters meet the community at SFJAZZ. Packages are held at 2026 prices.

${tiers}

Every package with its benefits: ${SITE}/sponsor-2027.md. Questions: ${SPONSOR_CONTACT_2027.email}.

## 2026

The 2026 conference ran Nov 10-12 at SFJAZZ. Thank you to every speaker, sponsor, volunteer and attendee. The talks are out. Photos are coming.

${videos2026Lines().join("\n")}

The schedule with every talk and speaker, the sponsors, the companies in the room and the crew: ${SITE}/2026.md.

## The monthly meetup

Talks and demos at a Ruby company in San Francisco. Free.

${upcomingMeetupsSection()}

Recordings and hosts: ${SITE}/meetup.md.

## SF Ruby all year round

- [Jobs](${SITE}/jobs.md): Ruby and Rails roles at SF-area startups, audited monthly.
- [Startups](${SITE}/startups.md): companies building on Ruby.
- [Videos](${SITE}/videos.md): conference talks and meetup recordings.
- [News](${SITE}/news.md): funding, launches, and hiring at Ruby companies.
- [About](${SITE}/about.md): what SF Ruby is and how to get in touch.
- Slack: ${SLACK_INVITE}
- Past conferences: [2026](${SITE}/2026.md), [2025 schedule](${SITE}/schedule-2025), [2025 speakers](${SITE}/speakers-2025), [2025 sponsors](${SITE}/sponsors-2025).
- Questions: ${CONTACT_EMAIL}
`;
}

// /2026: the 2026 conference as it happened, the homepage twin it used to be.
export function conference2026Markdown() {
  return `# San Francisco Ruby Conference 2026

> Nov 10-12, 2026 at SFJAZZ Center, San Francisco. Two days of Ruby talks for small teams and big teams, Day 1 AI-heavy and Day 2 AI-light, then a community day. Organized by [Evil Martians](https://evilmartians.com).

Year two of the conference, run by SF Ruby (${SITE}), the community for Ruby developers and founders in San Francisco. While Small teams were in a talk, Big teams were in a conversation group, then they swapped. Keynotes were for everyone. The talks are out, linked below. Photos are coming.

- The schedule on the site: ${SITE}/2026#schedule
- Next: the 2027 conference, ${CONFERENCE_2027.date} at SFJAZZ: ${SITE}/index.md

## Schedule

${scheduleSection()}

## Speakers

${speakersSection()}

## Sponsors

${sponsorsSection()}

Sponsor 2027: ${SITE}/sponsor-2027.md

## Companies in the room

${attendingSection()}

## Organizers and volunteers

${crewSection()}
`;
}

// --- Sponsor 2027 -----------------------------------------------------------
export function sponsor2027Markdown() {
  const format = format2027.map((f) => `- **${f.label}.** ${f.text}`).join("\n");
  const why = whySponsor2027
    .map((r) => `- **${r.title}.** ${r.text}`)
    .join("\n");
  const tiers = sponsorTiers2027
    .map((t) => {
      const head = `### ${t.name}: ${t.price ?? t.priceLabel}`;
      const benefits = t.benefits.map((b) => `- ${b}`).join("\n");
      return `${head}\n${t.description}\n${benefits}`;
    })
    .join("\n\n");
  const faq = sponsorFaq2027
    .map((q) => `**${q.question}** ${q.answer}`)
    .join("\n\n");
  const room = [...guests, ...organizers].map((c) => displayName(c.name));

  return `# Sponsor the San Francisco Ruby Conference 2027

> ${prospectus2027.headline} ${CONFERENCE_2027.date} at SFJAZZ, San Francisco.

${prospectus2027.audience} ${prospectus2027.founders} ${prospectus2027.meetups}

## The format

${format}

## On the 2026 stage

${teams2026}

${program2026Highlights.map((h) => `- **${h.name}**, ${h.role}. ${h.line} [Watch](${highlightUrl(h)})`).join("\n")}

## Why sponsor

${why}

## 2027 packages

${prospectus2027.earlyText}

${tiers}

## 2026 sponsors

${sponsorsSection()}
${room.length ? `\n## Companies in the room in 2026\n\n${room.join(" · ")}\n` : ""}
## Questions

${faq}

## Contact

${prospectus2027.nextStep} Email ${SPONSOR_CONTACT_2027.email}. The conference: ${SITE}/index.md.
`;
}

// --- Convince your manager --------------------------------------------------
export function managerMarkdown() {
  return `# Convince your manager

> An email to send your manager for the San Francisco Ruby Conference 2026, Nov 10-12 at SFJAZZ, with the costs. Copy, fill in the brackets, send.

## Email subject

\`\`\`text
${emailSubject}
\`\`\`

## Email body

\`\`\`text
${emailBody}
\`\`\`

Every talk, with its abstract, is in the schedule: ${SITE}/index.md. Teams of five get 10% off and a segment on stage: ${SITE}/team. Register: ${ticketLink("manager-md")}.
`;
}

// --- Sponsor 2026 -----------------------------------------------------------
export function sponsorMarkdown() {
  const stats = sponsorStats2026
    .map((s) => `- ${s.label}: ${s.value}`)
    .join("\n");
  const why = whySponsor2026
    .map((r) => `- **${r.title}.** ${r.text}`)
    .join("\n");
  const tiers = sponsorTiers2026
    .map((t) => {
      const head = `### ${t.name}${t.price ? `: ${t.price}` : ""}`;
      const benefits = t.benefits.map((b) => `- ${b}`).join("\n");
      const pay = t.paymentLink ? `\nPay by card: ${t.paymentLink}` : "";
      return `${head}\n${t.description}\n${benefits}${pay}`;
    })
    .join("\n\n");
  const attendingNames = [...guests, ...organizers].map((c) =>
    displayName(c.name),
  );
  const room = attendingNames.length
    ? `## Who is in the room

${attendingNames.join(" · ")}

`
    : "";

  return `# Sponsor the San Francisco Ruby Conference 2026

> Meet an expected 400 Ruby engineers and founders at SFJAZZ on Nov 10-11.

## 2026 sponsorship tiers

${tiers}

## Why sponsor

${why}

## 2026 in numbers

${stats}

## 2026 sponsors so far

${sponsorsSection()}

SF Ruby 2025 was sold out. ${Object.keys(sponsors2025).length} sponsors including Chime, bolt.new, Cisco, Gusto and Temporal made it possible: ${SITE}/sponsors-2025.

${room}## Contact

Questions, or a custom package: ${SPONSOR_CONTACT.email}. The conference program, speakers and venue: ${SITE}/index.md.
`;
}

// --- Meetup -----------------------------------------------------------------
function recordingMarkdown(r) {
  const talksList = (r.talks || [])
    .map((t) => {
      const at = t.timestamp
        ? ` (https://youtu.be/${r.youtubeId}?t=${t.timestamp})`
        : "";
      const co = t.company ? `, ${t.company}` : "";
      return `  - ${plain(t.title)}, by ${t.speaker}${co}${at}`;
    })
    .join("\n");
  return `### ${plain(r.title)}\n${fmtDate(r.date)}${r.venue ? ` · ${r.venue}` : ""}\nFull video: https://youtu.be/${r.youtubeId}\n${talksList}`;
}

export function meetupMarkdown() {
  const hosts = getAllHosts()
    .map((h) => `- **[${h.name}](${h.url})** (${h.tag}): ${plain(h.summary)}`)
    .join("\n");
  const latest = getLatestMeetupRecordings(2)
    .map(recordingMarkdown)
    .join("\n\n");

  return `# SF Ruby Meetup

> The monthly SF Ruby meetup: talks, startup demos, and networking with founders and engineers building with Ruby. Free, every month, in San Francisco. RSVP on [Luma](${LUMA_CALENDAR}).

## Next meetups

${upcomingMeetupsSection()}

## Take part

- All events and RSVPs: ${LUMA_CALENDAR}
- Submit a talk: https://forms.gle/EZLqENWd5VjiLduq8
- Demo your startup: https://docs.google.com/forms/d/e/1FAIpQLSdTg1VZIMOyWqffBZgsQxxWbSWYOKmp_kFVnQhtJvlgvdabyw/viewform?usp=send_form
- Host the meetup at your office: ${SITE}/host

## Latest recordings

Every talk is on YouTube. The full library: ${SITE}/videos.md.

${latest}

## Hosts

These companies open their doors to the Ruby community.

${hosts}

## Between meetups

- Slack: ${SLACK_INVITE}
- Newsletter: ${NEWSLETTER}
- Photos: ${SITE}/photos
- The conference, ${CONFERENCE_2027.date}: ${SITE}/index.md
`;
}

// --- Jobs -------------------------------------------------------------------
export function jobsMarkdown() {
  const jobs = getSortedJobs();
  const body = jobs
    .map((j) => {
      const startup = j.startupId ? getStartup(j.startupId) : null;
      const sponsor = j.sponsorId ? getSponsor(j.sponsorId) : null;
      // Inline-company listings carry their own companyName; sponsors and
      // startups resolve through their rosters.
      const company = startup?.name || sponsor?.name || j.companyName || "";
      const heading = company ? `${j.title} at ${company}` : j.title;
      const meta = [j.location, j.type, j.salary].filter(Boolean).join(" · ");
      const chips = j.chips?.length ? `\nTags: ${j.chips.join(", ")}` : "";
      const site = startup?.url || sponsor?.url ? `\nCompany: ${startup?.url || sponsor?.url}` : "";
      return `### ${heading}
${meta}${chips}
${plain(j.description)}
Apply: ${j.url}${site}`;
    })
    .join("\n\n");

  return `# SF Ruby Jobs

> ${jobs.length} Ruby and Rails engineering roles, mostly at San Francisco startups. Curated and audited monthly. See ${SITE}/jobs for the live board.

${body}
`;
}

// --- Startups ---------------------------------------------------------------
export function startupsMarkdown() {
  const startups = getAllStartups();
  const body = startups
    .map((s) => {
      const facts = [
        s.url && `Website: ${s.url}`,
        s.founded && `Founded: ${s.founded}`,
        s.funding && `Funding: ${s.funding}`,
        s.valuation && `Valuation: ${s.valuation}`,
        s.isYC && "Y Combinator",
      ]
        .filter(Boolean)
        .join(" · ");
      const news = s.news ? `\nLatest: ${plain(s.news)}` : "";
      return `### ${s.name}
${facts}
${plain(s.description)}${news}`;
    })
    .join("\n\n");

  return `# SF Ruby Startups

> ${startups.length} companies building on Ruby, many of which have demoed at SF Ruby. See ${SITE}/startups for the live list.

${body}
`;
}

// --- Videos (conference talks + meetup recordings) --------------------------
export function videosMarkdown() {
  const confTalks = Object.values(talks)
    .map((t) => {
      const speaker = t.speakerId ? getSpeaker(t.speakerId)?.name : "";
      const who = speaker ? ` by ${speaker}` : "";
      const link = t.youtubeId
        ? ` ([watch](https://youtu.be/${t.youtubeId}))`
        : t.blogPost
          ? ` ([blog post](${t.blogPost}))`
          : "";
      return `- **${plain(t.title)}**${who}${link}\n  ${plain(t.description)}`;
    })
    .join("\n");

  const recordings = getAllMeetupRecordings()
    .map(recordingMarkdown)
    .join("\n\n");

  return `# SF Ruby Talks & Recordings

> Conference talks from SF Ruby Conf and recordings of the monthly SF Bay Area Ruby meetups. See ${SITE}/videos for the browsable library.

## SF Ruby Conference 2026 talks
${videos2026Lines().join("\n")}

## SF Ruby Conference 2025 talks
${confTalks}

## Meetup recordings
${recordings}
`;
}

// --- News -------------------------------------------------------------------
export function newsMarkdown() {
  const items = [...news].sort((a, b) => (a.date < b.date ? 1 : -1));
  const body = items
    .map((n) => {
      const co = n.startupName ? ` · ${n.startupName}` : "";
      const src = n.source ? ` (${n.source})` : "";
      return `### ${plain(n.headline)}
${fmtDate(n.date)} · ${n.category}${co}
${plain(n.summary)}
Source${src}: ${n.link}${(n.reactions ?? [])
        .map((r) => `\nReaction: ${plain(r.author)}, "${plain(r.title)}": ${r.link}`)
        .join("")}`;
    })
    .join("\n\n");

  return `# SF Ruby News

> A running feed of funding, launches, and hiring at companies that run on Ruby. ${items.length} items. See ${SITE}/news for search and filters, or ${SITE}/news/rss.xml for the feed.

${body}
`;
}

// --- About ------------------------------------------------------------------
export function aboutMarkdown() {
  return `# About SF Ruby

> The community for Ruby developers and founders in San Francisco. Organized by Evil Martians.

## Our mission
SF Ruby exists to promote Ruby as the language of choice for new startups, showcase real Ruby companies, and support founders and engineers with content, meetups, jobs, and resources. We believe Ruby is the best language for building web applications, and San Francisco is where the most ambitious Ruby startups are born. Our goal is to connect the Ruby community and help it thrive.

## What we do
- **Monthly meetups** with talks, demos, and networking: ${SITE}/meetup.md. RSVP on [Luma](${LUMA_CALENDAR}).
- **Annual conference.** The San Francisco Ruby Conference is back at SFJAZZ on ${CONFERENCE_2027.date}: ${SITE}/index.md. The 2026 conference, Nov 10-12: ${SITE}/2026.md.
- **Startup directory.** Ruby startups in the Bay Area, from pre-seed to public companies: ${SITE}/startups.md.
- **Jobs board.** Ruby and Rails roles, audited monthly: ${SITE}/jobs.md. Companies post at ${SITE}/jobs/post.
- **Scholarship program.** Free conference tickets for students and early-career Rubyists new to the community: ${SITE}/scholarship.md.
- **Videos and news.** ${SITE}/videos.md and ${SITE}/news.md.

## Organized by
SF Ruby is organized by [Evil Martians](https://evilmartians.com), a product development consultancy and open source powerhouse. We build and maintain popular Ruby gems and contribute to Rails core.

## Get in touch
- Email: ${CONTACT_EMAIL}
- Slack: ${SLACK_INVITE}
- Newsletter: ${NEWSLETTER}
- X: https://x.com/inazarova
- Sponsor the conference: ${SITE}/sponsor-2026.md
`;
}

// --- Scholarship ------------------------------------------------------------

export function scholarshipMarkdown() {
  return `# Scholarship Program

> A free ticket to the San Francisco Ruby Conference 2026 (Nov 10-12 at SFJAZZ) for students learning Ruby. Recent grads, career changers, and self-taught developers are welcome to apply too. No Ruby experience needed. Apply by ${DEADLINE_DISPLAY}.

## What it includes
- A full conference ticket: all three days, every talk, workshop, and networking session.
- A Slack channel with the other scholars, before, during, and after the conference.
- A scholars' meet-up early on the first day.

Travel, lodging, and meals are not covered. We're unable to support the visa process.

## Who can apply
- Students come first: high school, college, or bootcamp.
- Recent grads, career changers, and self-taught developers are welcome to apply too.
- No Ruby experience needed, from day one to already writing code.
- People from groups underrepresented in tech are especially welcome.

You can apply from anywhere, as long as you can be in San Francisco on November 10-12.

## How to apply
The form takes a few minutes: ${SCHOLARSHIP_APPLICATION_URL}. Apply by ${DEADLINE_DISPLAY}. We review applications as they come in and reply to everyone within a few days of the deadline. Questions: ${SCHOLARSHIP_EMAIL}.

## FAQ
${FAQ_ITEMS.map((item) => `### ${item.question}\n${plain(item.answer)}`).join("\n\n")}
`;
}

export function lunchMarkdown() {
  const row = (p) =>
    `| ${p.name}${p.days ? ` (${p.days})` : ""} | ${p.kitchen} | ${p.address} | ${p.walk} min | ~${p.seats} | ${p.yelp.toFixed(1)} (${p.reviews}) | $${p.lunch}${p.lunchNote ? ` (${p.lunchNote})` : ""} | ${p.signature} | ${p.veg} | ${p.fish ?? "None on the menu"} | ${p.hours} | [Menu](${p.menu}) |`;
  const evening = (p) =>
    `- **${p.name}**, ${p.address}: ${p.kitchen}. ${p.walk} min walk. ${p.hours}. ${p.note}${p.capacity ? ` ${p.capacity}.` : ""}${p.yelp ? ` Yelp ${p.yelp.toFixed(1)} (${p.reviews}).` : ""} [${p.linkLabel}](${p.link})`;
  const breaks = days
    .slice(0, 2)
    .map((d) => {
      const b = d.blocks.find((x) => x.kind === "lunch");
      return `- ${d.weekday}: ${formatTime(b.start)} to ${formatTime(b.end)}`;
    })
    .join("\n");
  return `# Lunch plans

> Where to eat near SFJAZZ during the San Francisco Ruby Conference. Make plans with other attendees in ${SLACK_CHANNEL} on [Slack](${SLACK_INVITE}).

${breaks}

| Place | Kitchen | Address | Walk | Seats (est.) | Yelp | Lunch | Signature | Vegetarian | Fish | Hours | Menu |
|---|---|---|---|---|---|---|---|---|---|---|---|
${lunchPlaces.map(row).join("\n")}

## After the talks
${afterTalks.map(evening).join("\n")}

${LUNCH_NOTE} ${MAP_CREDIT}.
`;
}

// --- Page registry (drives the .md endpoint, llms.txt and llms-full.txt) ----
const RENDERERS = {
  index: homeMarkdown,
  "sponsor-2027": sponsor2027Markdown,
  2026: conference2026Markdown,
  lunch: lunchMarkdown,
  manager: managerMarkdown,
  "sponsor-2026": sponsorMarkdown,
  meetup: meetupMarkdown,
  jobs: jobsMarkdown,
  startups: startupsMarkdown,
  videos: videosMarkdown,
  news: newsMarkdown,
  about: aboutMarkdown,
  scholarship: scholarshipMarkdown,
};

export const PAGES = TWINS.map((t) => {
  const render = RENDERERS[t.slug];
  if (!render)
    throw new Error(
      `No Markdown renderer for /${t.slug}.md (see src/lib/markdown-twins.js)`,
    );
  return { ...t, render };
});

const CONFERENCE_SLUGS = ["index", "sponsor-2027", "2026", "lunch", "manager", "sponsor-2026", "scholarship"];

export function llmsTxt() {
  const link = (p) => `- [${p.title}](${SITE}/${p.slug}.md): ${p.description}`;
  const conference = PAGES.filter((p) => CONFERENCE_SLUGS.includes(p.slug)).map(
    link,
  );
  const community = PAGES.filter((p) => !CONFERENCE_SLUGS.includes(p.slug)).map(
    link,
  );

  return `# SF Ruby

> The community for Ruby developers, founders, and startups in San Francisco: the San Francisco Ruby Conference (${CONFERENCE_2027.date} at SFJAZZ), a monthly meetup, a curated Ruby/Rails jobs board, a startup directory, talk recordings, and a running feed of Ruby company news. Organized by Evil Martians.

Every page below is available as Markdown by appending \`.md\` to its URL, or by requesting the HTML URL with an \`Accept: text/markdown\` header. All of them in one file: ${SITE}/llms-full.txt.

## Conference
${conference.join("\n")}

## Community
${community.join("\n")}

## Also
- Tickets: ${ticketLink2027("llms-txt")}
- Meetup RSVPs: ${LUMA_CALENDAR}
- Slack: ${SLACK_INVITE}
- Newsletter: ${NEWSLETTER}
- News feed (RSS): ${SITE}/news/rss.xml
- 2026 archive: ${SITE}/2026
- 2025 archive: ${SITE}/schedule-2025, ${SITE}/speakers-2025, ${SITE}/sponsors-2025
- Contact: ${CONTACT_EMAIL}
`;
}

export function llmsFullTxt() {
  return PAGES.map(
    (p) => `<!-- ${SITE}/${p.slug}.md -->\n\n${p.render().trimEnd()}`,
  ).join("\n\n\n");
}
