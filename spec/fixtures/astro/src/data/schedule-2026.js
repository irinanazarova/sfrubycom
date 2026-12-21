export const days = [
  { n: 1, date: "2026-11-10", theme: "AI-heavy", tagline: "Agents in production.", links: [{ label: "Send an email", href: "mailto:hi@sfruby.com" }], blocks: [
    { start: "8:00", end: "9:00", kind: "doors" },
    { start: "9:00", end: "9:10", kind: "welcome", host: "Amanda Kinney" },
    { start: "9:10", end: "9:45", kind: "keynote", audience: "all", sessions: [{ speaker: "Grace Hopper", org: "Fin", title: "Compilers for agents" }] },
    { start: "10:05", end: "11:00", kind: "talks", audience: "startups", sessions: [{ start: "10:05", speaker: "Linus Pauling", org: "Unicorn Co", title: "TBD" }],
      group: { audience: "household", title: "Big teams: agentic coding", hosts: ["Mike Dalton"] } },
    { start: "11:00", end: "12:30", kind: "lunch", extra: { title: "Coffee bean swap", where: "Lobby", note: "Bring a bag." } },
    { start: "18:00", end: "21:00", kind: "event", title: "Hack Night", where: "AngelList", href: "https://luma.com/hacknight" },
  ] },
];
