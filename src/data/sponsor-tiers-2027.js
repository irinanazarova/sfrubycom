// What a 2027 sponsorship costs and includes, for src/pages/sponsor-2027.astro.
//
// Separate from sponsor-tiers-2026.js on purpose: that file is what 2026 was
// sold at, and /sponsor-2026 keeps rendering it until the 2026 conference is
// over. Prices here are held at the 2026 numbers even though 2027 is one day
// of talks instead of two. Only 2025 is a completed, sold-out conference.
//
// There are no Stripe links here. The 2026 payment links are tied to 2026
// records, and a 2027 sponsor paying through one would land in the wrong year.
// Every tier routes to email until 2027 links exist.

export const CONFERENCE_2027 = {
  date: "September 9, 2027",
  venue: "SFJAZZ",
  city: "San Francisco",
  attendanceTarget: 450,
  // Community days around the talks. Sponsors on Ruby or Pickaxe can host one
  // of their events (communityHost2027 below).
  communityDays: "September 8 and 10, 2027",
  programLine: "One day of talks, with community days on September 8 and 10.",
  // Public since the 2026 conference; the homepage sells it.
  lumaUrl: "https://luma.com/sfrubyconf2027",
};

export const sponsorTiers2027 = [
  {
    name: "Pickaxe",
    price: "$20,000",
    description: "Bring a larger team, meet engineers at your exhibition space, and keep hiring through a year of job postings.",
    featured: true,
    label: "Year-round hiring",
    comparison: ["Premium", "Up to 10", "Unlimited for a year", "Host one, first pick", "Every conference material", "Opening & closing", "Dedicated spotlight"],
    benefits: [
      "Premium exhibition space",
      "Up to 10 conference tickets",
      "Unlimited SF Ruby job board postings for a year",
      "Host a community event, with first pick",
      "Logo on every conference material",
      "Named in the opening and closing remarks",
      "Social media spotlight",
    ],
  },
  {
    name: "Ruby",
    price: "$10,000",
    description: "Give your engineers and recruiters a dedicated place to meet the community.",
    comparison: ["Dedicated", "Up to 5", "3 postings", "Host one", "Website & print", "Opening", "Recognition"],
    benefits: [
      "Dedicated exhibition space",
      "Up to 5 conference tickets",
      "3 SF Ruby job board postings",
      "Host a community event",
      "Logo on the website and printed materials",
      "Named in the opening remarks",
      "Social media recognition",
    ],
  },
  {
    name: "Emerald",
    price: "$4,000",
    description: "Join the conversations with a small team and promote an open role.",
    comparison: ["Not included", "Up to 2", "1 posting", "Not included", "Website & print", "Opening", "Recognition"],
    benefits: [
      "Up to 2 conference tickets",
      "1 SF Ruby job board posting",
      "Logo on the website and printed materials",
      "Named in the opening remarks",
      "Social media recognition",
    ],
  },
  // Hosting comes with Ruby and Pickaxe and is sold with nothing else, so
  // the afterparty is no longer a package of its own. The host covers the
  // space, food and drinks; we bring the program and the attendees.
  {
    name: "Host a community event",
    price: null,
    priceLabel: "With Ruby or Pickaxe",
    label: "Community days",
    cta: "Ask about hosting",
    description: "Make one of the community events yours. You cover the space, food and drinks. We bring the program and the people.",
    benefits: [
      "A hackathon, a Rails Girls workshop or the afterparty",
      "At your office or a venue we choose together",
      "The only sponsor brand at the event",
      "Your engineers as hosts, coaches or judges",
      "A Luma page, a place on the conference schedule and social media promotion",
    ],
  },
];

// Who has signed for 2027, by company name as it appears on /jobs, and the
// tier name from sponsorTiers2027 above. A sponsor on a tier that includes job
// board postings is pinned on /jobs from the day it is added here
// (isJobBoardSponsor in sponsors.js) and qualifies for the board under the
// inclusion policy. Example: { name: "Fin", tier: "Ruby" }.
export const sponsors2027 = [];

// Where a 2027 sponsor writes.
export const SPONSOR_CONTACT_2027 = {
  email: "irina@evilmartians.com",
  subject: "SF Ruby 2027 Sponsorship",
};

export const PROSPECTUS_2027_PDF = "/sfruby-2027-prospectus.pdf";
export const prospectus2027 = {
  headline: "Meet the Ruby engineers you want on your team.",
  audience: "Connect with senior and staff engineers, open-source authors, and founders in the Bay Area Ruby community and beyond.",
  founders: "About 25% of attendees are founders or founding engineers.",
  meetups: "Every month, 60 to 100 engineers come to the SF Ruby meetup.",
  foundersSource: "The founders share is an estimate by SF Ruby organizers.",
  productTitle: "Meet the people choosing the stack",
  productText: "Founders and founding engineers build products and choose the tools behind them. For developer tools and infrastructure teams, SF Ruby is a place for product conversations, demos at your exhibition space, and technical feedback.",
  earlyTitle: "Put SF Ruby in your 2027 hiring plan",
  earlyText: "2027 packages are held at 2026 prices. We schedule invoicing around your budget cycle.",
  nextStep: "Tell us your hiring goals, preferred package and budget timing.",
};

// Who was on the 2026 stage, for a CTO deciding whether their peers are in
// the room. Names and companies a Sentry or Figma engineering leader
// recognizes. `video` is a YouTube id from videos-2026.js, `start` a second
// offset; Garry Tan spoke by video inside the opening keynote.
// Ryan Sherlock's title: rubyonrails.org/world/2026/speakers/ryan-sherlock.
export const program2026Highlights = [
  { name: "Garry Tan", role: "President & CEO, Y Combinator", line: "Opened the conference by video: Ruby's best years might be ahead of it.", video: "lsYyTPKoHEM", start: 49 },
  { name: "Ryan Sherlock", role: "Senior Director of Engineering, Fin", line: "How Fin ships when agents write over 95% of pull requests in a three-million-line Rails monolith.", video: "1fE5jYEPPCI" },
  { name: "CJ Avilla", role: "Anthropic", line: "Built AI agents into a Rails app live on stage, on Claude Managed Agents.", video: "CVGV2U55ypY" },
  { name: "Alex Coomans", role: "Persona", line: "Keeping state safe across threads, fibers and jobs in Persona's identity platform.", video: "Vt0qFBcNpLE" },
  { name: "Peter Zhu", role: "Ruby core committer, Shopify", line: "Works on Ruby's garbage collector at Shopify.", video: "0J15n70WU2c" },
];
export const youtubeUrl = (h) => `https://www.youtube.com/watch?v=${h.video}${h.start ? `&t=${h.start}s` : ""}`;

// From the 2026 attendee snapshot (src/content/attending-companies.json).
export const teams2026 = "Teams from Figma, Cisco, Gusto, Persona, Shopify, Chime and Workday came to the 2026 conference.";

// 2027 attendance is a target; 2025 is the only completed, sold-out year.
export const sponsorStats2027 = [
  { value: String(CONFERENCE_2027.attendanceTarget), label: "2027 attendance target" },
  { value: "60-100", label: "Engineers at every monthly meetup" },
  { value: "3,000+", label: "Luma subscribers" },
  { value: "800", label: "Slack members" },
];

export const tierComparisonLabels2027 = [
  "Exhibition space", "Conference tickets", "Job board", "Community event", "Logo placement", "Stage acknowledgment", "Social media",
];

export const sponsorFaq2027 = [
  { question: "What does an inquiry reserve?", answer: "An inquiry starts a conversation. Availability, any hold period, and the steps to confirm your sponsorship are agreed with you in writing." },
  { question: "Can we use our 2027 budget?", answer: "We can schedule invoicing around your finance team's needs. Include your budget timing and procurement requirements in your inquiry." },
  { question: "What should we plan for on site?", answer: "Pickaxe and Ruby include exhibition space. Ask us to confirm placement, dimensions, equipment, staffing access, and exhibition hours as part of your proposal." },
  { question: "Who pays for a community event?", answer: "The host covers the space, food and drinks, at your office or a venue we choose together. We plan the program, find the coaches or judges with you, and bring the attendees. Pickaxe sponsors choose their event first." },
  { question: "When do job-board benefits start?", answer: "We'll agree the start date with you. Pickaxe includes unlimited postings for a year; Ruby includes three postings; Emerald includes one." },
  { question: "How do we choose the right package?", answer: "Tell us which roles and locations you're hiring for, how many colleagues will attend, and whether you want exhibition space. For product sponsors, tell us who uses your product and what you'd like to demonstrate." },
];

export function sponsorInquiry2027(tier) {
  const packageName = tier ? `${tier.name} (${tier.price || tier.priceLabel})` : "2027 sponsorship";
  return {
    subject: `SF Ruby 2027 — ${packageName}`,
    body: `Hi Irina,\n\nWe're interested in ${packageName} for SF Ruby 2027.\n\nCompany:\nHiring goals / product audience:\nRoles and hiring locations:\nTeam size attending:\nBudget and invoice timing:\n\nPlease send availability, package details, and reservation terms.\n`,
  };
}

// Why a large engineering company sponsors, as opposed to why a startup does.
// `icon` is a Heroicons outline path, the same convention as the 2026 file.
export const whySponsor2027 = [
  {
    title: "Hire Ruby engineers",
    text: "Meet senior and staff engineers, open-source authors, and builders with experience taking products from an idea to production. Bring your engineers and recruiters into the conversations.",
    icon: "M21 13.255A23.931 23.931 0 0112 15c-3.183 0-6.22-.62-9-1.745M16 6V4a2 2 0 00-2-2h-4a2 2 0 00-2 2v2m4 6h.01M5 20h14a2 2 0 002-2V8a2 2 0 00-2-2H5a2 2 0 00-2 2v10a2 2 0 002 2z",
  },
  {
    title: "Build your engineering brand",
    text: "Help Ruby engineers get to know the team behind your company: the systems you build, the problems you solve, and the people they could work with.",
    icon: "M11.049 2.927c.3-.921 1.603-.921 1.902 0l1.519 4.674a1 1 0 00.95.69h4.915c.969 0 1.371 1.24.588 1.81l-3.976 2.888a1 1 0 00-.363 1.118l1.518 4.674c.3.922-.755 1.688-1.538 1.118l-3.976-2.888a1 1 0 00-1.176 0l-3.976 2.888c-.783.57-1.838-.196-1.538-1.118l1.518-4.674a1 1 0 00-.363-1.118l-3.976-2.888c-.783-.57-.38-1.81.588-1.81h4.914a1 1 0 00.951-.69l1.519-4.674z",
  },
  {
    title: "Get customers",
    text: "Present your product to the teams that run Ruby in production, from a two-person startup to a public company.",
    icon: "M17 20h5v-2a3 3 0 00-5.356-1.857M17 20H7m10 0v-2c0-.656-.126-1.283-.356-1.857M7 20H2v-2a3 3 0 015.356-1.857M7 20v-2c0-.656.126-1.283.356-1.857m0 0a5.002 5.002 0 019.288 0M15 7a3 3 0 11-6 0 3 3 0 016 0z",
  },
  {
    title: "Promote Ruby",
    text: "Ruby's future is in our hands. Play your part by showing up for the community that maintains the stack you run on.",
    icon: "M4.318 6.318a4.5 4.5 0 000 6.364L12 20.364l7.682-7.682a4.5 4.5 0 00-6.364-6.364L12 7.636l-1.318-1.318a4.5 4.5 0 00-6.364 0z",
  },
];

// What the sponsor is buying a place at. One line each, rendered as a list.
export const format2027 = [
  {
    label: "One day of talks",
    text: "September 9, 2027 at SFJAZZ, one stage, with community days on September 8 and 10.",
  },
  {
    label: "Two audiences",
    text: "Small teams and big teams, served on purpose. Ruby runs the startup and the public company in the same room.",
  },
  {
    label: "Organized networking",
    text: "Attendees tell us what they are working on when they register, and we group them. This is the part people come back for.",
  },
  {
    label: "The same venue",
    text: "SFJAZZ in Hayes Valley, the same room as the 2026 conference.",
  },
];
