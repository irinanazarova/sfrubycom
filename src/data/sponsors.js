import { sponsorTiers2027, sponsors2027 } from "./sponsor-tiers-2027.js";

// ============================================================
// SF Ruby Conference 2026 — current sponsors
// Rendered on the homepage (#sponsors-2026 section + hero ticker).
// Tier order here is display order; headingClass colors the tier heading.
// size drives how big the logo cards render (SponsorTiers.astro): "xl" for
// Pickaxe, "lg" for Ruby, "md" for Emerald and the single-sponsor tiers
// (Coffee, Speaker Dinner, Community, Passport) that share one row, "sm" for
// Travel, "xs" for Media; Travel and Media share the last row. The size
// hierarchy is the visual part of what a sponsor pays for, so keep it in step
// with the prices on /sponsor-2026.
// logoWidth/logoHeight are the file's intrinsic pixel dimensions (sips -g
// pixelWidth -g pixelHeight public/<logo>). They must be present and correct:
// the hero ticker animates translateX(-100%), which resolves against content
// width, so a logo without a reserved aspect ratio renders 0px wide until it
// loads and the strip's width jumps mid-animation (Safari glitches on that).
// The hero ticker draws logos as white silhouettes. A logo with art cut out of
// a filled shape (CodeRabbit's rabbit in its circle) turns into a solid blob
// that way, so it sets tickerLogo to the brand's own dark-background file,
// which the ticker shows as it is, without the filter.
// ============================================================

// The organizers' card, drawn in the sponsor section to the left of Pickaxe
// and at its size. It is kept out of conference2026SponsorTiers on purpose:
// that list feeds the hero ticker, the boosted islands in "Ruby companies
// you'll meet", /jobs pinning and the Markdown twin, all of which mean
// companies that paid. SponsorTiers.astro puts the two together for display.
export const conference2026OrganizerTier = {
  tier: "Organizers",
  box: "xl",
  size: "xl",
  shareRow: true, // shares the row with Pickaxe
  headingClass: "text-ruby-600",
  sponsors: [
    {
      // public/images/logo_evilmartians_horizontal.png with the white
      // wordmark recolored to the plum of the stacked logo, for a white card.
      name: "Evil Martians",
      logo: "/sponsor_evilmartians.png",
      logoWidth: 1856,
      logoHeight: 432,
      tallLockup: true, // the characters are twice the wordmark's height
      url: "https://evilmartians.com/",
    },
  ],
};

export const conference2026SponsorTiers = [
  {
    tier: "Pickaxe Sponsor",
    box: "xl",
    size: "xl",
    shareRow: true, // shares the row with the Organizers card on its left
    headingClass: "text-ruby-600",
    sponsors: [
      {
        name: "Buildkite",
        logo: "/sponsor_buildkite.svg",
        logoWidth: 962,
        logoHeight: 160,
        url: "https://buildkite.com/",
      },
    ],
  },
  {
    tier: "Ruby Sponsors",
    box: "ruby",
    size: "lg",
    headingClass: "text-ruby-600",
    sponsors: [
      {
        name: "Typesense",
        logo: "/sponsor_typesense.png",
        logoWidth: 824,
        logoHeight: 185,
        url: "https://typesense.org/",
      },
      {
        name: "WorkOS",
        logo: "/sponsor_workos.svg",
        logoWidth: 126,
        logoHeight: 24,
        url: "https://workos.com/",
      },
      {
        name: "Fin",
        logo: "/sponsor_fin.png",
        logoWidth: 799,
        logoHeight: 310,
        url: "https://fin.ai/",
      },
      {
        name: "Persona",
        logo: "/sponsor_persona.png",
        logoWidth: 1000,
        logoHeight: 263,
        url: "https://withpersona.com/",
      },
      {
        name: "Laravel Cloud",
        logo: "/sponsor_laravel.svg",
        logoWidth: 1974,
        logoHeight: 203,
        wideLockup: true, // long mark+wordmark: capped by width, not height
        url: "https://laravel.com/cloud",
      },
      {
        // sponsor_superconductor.png is their pre-rebrand wordmark and stays
        // with the 2025 archive. They publish only a dark-background wordmark,
        // so this is it with the white ink swapped for their own dark surface
        // colour, which is what makes it read on a white card.
        name: "Superconductor",
        logo: "/sponsor_superconductor.svg",
        logoWidth: 727,
        logoHeight: 102,
        wideLockup: true, // 7.1:1, same trade as Laravel Cloud above
        url: "https://www.superconductor.com/",
      },
      {
        name: "Gusto",
        logo: "/sponsor_gusto.svg",
        logoWidth: 147,
        logoHeight: 56,
        url: "https://gusto.com/",
      },
      {
        // Figma's own lockup and white wordmark, cropped to the art (their
        // files centre it on a 1024x640 canvas). Their guidelines forbid
        // modifying the mark, so the ticker gets the white wordmark rather
        // than the five-colour mark flattened by brightness-0 invert.
        name: "Figma",
        logo: "/sponsor_figma.svg",
        logoWidth: 640,
        logoHeight: 179,
        tickerLogo: "/sponsor_figma_white.svg", // 600x223, shown unfiltered
        url: "https://www.figma.com/",
      },
    ],
  },
  {
    tier: "Coffee Sponsor",
    box: "emerald",
    size: "md",
    shareRow: true, // sits beside the other single-sponsor tier
    headingClass: "text-ruby-600",
    sponsors: [
      {
        name: "AppSignal",
        logo: "/sponsor_appsignal.png",
        logoWidth: 852,
        logoHeight: 182,
        url: "https://www.appsignal.com/",
      },
    ],
  },
  {
    tier: "Speaker Dinner Sponsor",
    box: "emerald",
    size: "md",
    shareRow: true, // sits beside the other single-sponsor tiers
    headingClass: "text-ruby-600",
    sponsors: [
      {
        name: "CodeRabbit",
        logo: "/sponsor_coderabbit.svg",
        logoWidth: 2152,
        logoHeight: 314,
        tickerLogo: "/sponsor_coderabbit_white.svg", // 2152x313, same box
        wideLockup: true, // 6.9:1, same trade as Laravel Cloud above
        url: "https://www.coderabbit.ai/",
      },
    ],
  },
  {
    tier: "Community Sponsor",
    box: "emerald",
    size: "md",
    shareRow: true, // shares the row with Coffee and Speaker Dinner
    headingClass: "text-indigo-500", // the logo royal blue
    sponsors: [
      {
        // Charcoal, medium cut (21-45px tall) from the Mux press kit.
        name: "Mux",
        logo: "/sponsor_mux.svg",
        logoWidth: 154,
        logoHeight: 48,
        url: "https://www.mux.com/",
      },
    ],
  },
  {
    // Ruby-priced like Coffee and Speaker Dinner, so it sits in their row
    // at their size.
    tier: "Passport Sponsor",
    box: "emerald",
    size: "md",
    shareRow: true, // shares the row with Coffee, Speaker Dinner and Community
    headingClass: "text-ruby-600",
    sponsors: [
      {
        name: "Avo",
        logo: "/sponsor_avo.png",
        logoWidth: 485,
        logoHeight: 200,
        url: "https://avohq.io/",
      },
    ],
  },
  {
    tier: "Emerald Sponsors",
    box: "emerald",
    size: "md",
    headingClass: "text-grass-500",
    sponsors: [
      {
        name: "Beyond Finance",
        logo: "/sponsor_beyondfinance.png",
        logoWidth: 1060,
        logoHeight: 275,
        url: "https://www.beyondfinance.com/",
      },
      {
        name: "Order.co",
        logo: "/sponsor_orderco.png",
        logoWidth: 816,
        logoHeight: 172,
        url: "https://www.order.co/",
      },
      {
        name: "SumIt",
        logo: "/sponsor_sumit.png",
        logoWidth: 582,
        logoHeight: 127,
        url: "https://getsumit.com/",
      },
      {
        name: "TRMNL",
        logo: "/sponsor_trmnl.png",
        logoWidth: 1488,
        logoHeight: 310,
        url: "https://trmnl.com/",
      },
      {
        name: "Chatwoot",
        logo: "/sponsor_chatwoot.png",
        logoWidth: 859,
        logoHeight: 172,
        url: "https://www.chatwoot.com/",
      },
      {
        name: "Chime",
        logo: "/sponsor_chime.svg",
        logoWidth: 834,
        logoHeight: 256,
        url: "https://www.chime.com/",
      },
      {
        name: "FastRuby.io",
        logo: "/sponsor_fastruby.png",
        logoWidth: 335,
        logoHeight: 63,
        url: "https://www.fastruby.io/",
      },
      {
        // Full-color logo for light backgrounds, from neon.com/brand.
        name: "Neon",
        logo: "/sponsor_neon.svg",
        logoWidth: 157,
        logoHeight: 45,
        url: "https://neon.com/",
      },
    ],
  },
  {
    tier: "Travel Sponsors",
    size: "sm",
    shareRow: true, // shares the row with Media
    headingClass: "text-gray-500",
    sponsors: [
      {
        name: "37signals",
        logo: "/sponsor_travel_37signals.png",
        logoWidth: 612,
        logoHeight: 172,
        url: "https://37signals.com/",
      },
      {
        name: "Shopify",
        logo: "/sponsor_travel_shopify.png",
        logoWidth: 602,
        logoHeight: 172,
        url: "https://www.shopify.com/",
      },
      {
        name: "Hatchbox",
        logo: "/sponsor_travel_hatchbox.png",
        logoWidth: 829,
        logoHeight: 172,
        url: "https://hatchbox.io/",
      },
      {
        name: "Rebulk",
        logo: "/sponsor_travel_rebulk.png",
        logoWidth: 687,
        logoHeight: 172,
        url: "https://rebulk.com/",
      },
    ],
  },
  {
    tier: "Media Sponsors",
    size: "xs",
    shareRow: true, // shares the row with Travel
    headingClass: "text-gray-500",
    sponsors: [
      {
        name: "DevITjobs",
        logo: "/sponsor_info_devitjobs.png",
        logoWidth: 362,
        logoHeight: 172,
        url: "https://devitjobs.com/jobs/Ruby/all/all",
      },
      {
        name: "Speedshop",
        logo: "/sponsor_info_speedshop.png",
        logoWidth: 1042,
        logoHeight: 172,
        url: "https://www.speedshop.co/",
      },
    ],
  },
];

// ============================================================
// SF Ruby Conference 2025 — archive
// Everything below renders the /sponsors-2025 page (and getSponsor
// lookups for the jobs board). Do not add 2026 sponsors here.
// ============================================================

// Sponsor tier definitions
export const sponsorTiers = [
  // ACTIVE TIERS - Accepting new sponsors (9 days before conference)
  {
    name: "Post Production",
    price: "$7,000",
    description:
      "Sponsor conference recordings and reach attendees through video content.",
    benefits: [
      "Embedded logo on conference recordings",
      "Link to sponsor in description of conference recordings",
      "Job Postings promoted to attendees through Job Board",
      "Logo on conference website and printed materials",
      "Social media recognition",
      "1 complimentary conference ticket",
    ],
    available: 5,
    claimed: 0,
    stripelink: "https://buy.stripe.com/8x2bJ18bi9ylacgeuNe7m04",
    active: true,
  },
  {
    name: "Emerald",
    price: "$3,000",
    description: "Strong presence with quality branding and networking.",
    benefits: [
      "Logo on conference website and printed materials",
      "Sponsor acknowledgment during opening remarks",
      "Social media recognition",
      "1 complimentary conference ticket",
    ],
    available: 18,
    claimed: 14,
    stripelink: "https://buy.stripe.com/eVqeVd1MUh0NckofyRe7m03",
    active: true,
  },

  // INACTIVE TIERS - No longer accepting new sponsors
  {
    name: "Pickaxe ⛏️",
    price: "$15,000",
    description: "Premier sponsorship with maximum visibility and branding.",
    benefits: [
      "Prominent logo placement on all conference materials",
      "Featured sponsor acknowledgment during opening and closing remarks",
      "Dedicated sponsor spotlight on social media channels",
      "Premium exhibition space 16.5'x5.8'",
      "Opportunity to host a sponsored workshop, or a custom interactive experience",
      "5 complimentary conference tickets",
    ],
    available: 5,
    claimed: 3,
    stripelink: "",
    active: false,
  },
  {
    name: "Ruby",
    price: "$7,000",
    description:
      "High-visibility sponsorship with excellent branding opportunities.",
    benefits: [
      "Logo on conference website and printed materials",
      "Sponsor acknowledgment during opening remarks",
      "Social media recognition",
      "Exhibition space (5'x3.3') or branded gifts for attendees",
      "Lightning talk opportunity (5 minutes)",
      "2 complimentary conference tickets",
    ],
    available: 10,
    claimed: 8,
    stripelink: "https://buy.stripe.com/bJe8wP3V26m9bgk2M5e7m02",
    active: false,
  },
  {
    name: "Reception",
    price: "Special",
    description: "Exclusive sponsorship of the evening reception.",
    benefits: [
      "Exclusive branding at the reception event",
      "Logo on conference website and printed materials",
      "Special acknowledgment during the reception",
      "Social media recognition",
      "2 complimentary conference tickets",
    ],
    available: 1,
    claimed: 1,
    stripelink: "",
    active: false,
  },
  {
    name: "Travel",
    price: "Special",
    description: "Supporting speakers' travel to the conference.",
    benefits: [
      "Logo on conference website and printed materials",
      "Social media recognition",
      "Special acknowledgment",
    ],
    available: 5,
    claimed: 3,
    active: false,
  },
];

// Special sponsorship opportunities
export const specialOpportunities = [
  {
    name: "Reception",
    description: "Exclusive sponsorship of the evening reception on Day 1.",
    available: 1,
    claimed: 1,
  },
];

// Current sponsors data
export const sponsors = {
  chime: {
    id: "chime",
    name: "Chime",
    tier: "Pickaxe ⛏️",
    logo: "/sponsor_chime.png",
    url: "https://www.chime.com",
  },
  "bolt-new": {
    id: "bolt-new",
    name: "Bolt.new",
    displayName: "Bolt.new by Stackblitz", // For longer display names
    tier: "Pickaxe ⛏️",
    logo: "/sponsor_boltnew.png",
    url: "https://www.bolt.new",
  },
  cisco: {
    id: "cisco",
    name: "Cisco",
    tier: "Pickaxe ⛏️",
    logo: "/sponsor_cisco.png",
    url: "https://www.cisco.com",
  },
  gusto: {
    id: "gusto",
    name: "Gusto",
    tier: "Ruby",
    logo: "/sponsor_gusto.png",
    url: "https://www.gusto.com",
  },
  temporal: {
    id: "temporal",
    name: "Temporal",
    tier: "Ruby",
    logo: "/sponsor_temporal.png",
    url: "https://temporal.io/",
  },
  intercom: {
    id: "intercom",
    name: "Avo",
    tier: "Ruby",
    logo: "/sponsor_intercom.png",
    url: "https://intercom.com",
  },
  omada: {
    id: "omada",
    name: "Omada",
    tier: "Ruby",
    logo: "/sponsor_omada.png",
    url: "https://omadahealth.com",
  },
  avo: {
    id: "avo",
    name: "Avo",
    tier: "Ruby",
    logo: "/sponsor_avo.png",
    url: "https://avohq.io/",
  },
  thatch: {
    id: "thatch",
    name: "Thatch",
    tier: "Ruby",
    logo: "/sponsor_thatch.png",
    url: "https://thatch.com/",
  },
  finta: {
    id: "finta",
    name: "Finta",
    tier: "Ruby",
    logo: "/sponsor_finta.png",
    url: "https://finta.com/",
  },
  angellist: {
    id: "angellist",
    name: "AngelList",
    tier: "Ruby",
    logo: "/sponsor_angellist.png",
    url: "https://angellist.com",
  },
  planetscale: {
    id: "planetscale",
    name: "PlanetScale",
    tier: "Ruby",
    logo: "/sponsor_planetscale.png",
    url: "https://planetscale.com",
  },
  gitbutler: {
    id: "gitbutler",
    name: "GitButler",
    tier: "Reception",
    logo: "/sponsor_gitbutler.png",
    url: "https://gitbutler.com",
  },
  scout: {
    id: "scout",
    name: "Scout Monitoring",
    tier: "Emerald",
    logo: "/sponsor_scout.png",
    url: "https://scoutapm.com/",
  },
  typesense: {
    id: "typesense",
    name: "typesense",
    tier: "Emerald",
    logo: "/sponsor_typesense.png",
    url: "https://typesense.org/",
  },
  cedarcode: {
    id: "cedarcode",
    name: "Cedarcode",
    tier: "Emerald",
    logo: "/sponsor_cedarcode.png",
    url: "https://www.cedarcode.com/",
  },
  "planet-argon": {
    id: "planet-argon",
    name: "Planet Argon",
    tier: "Emerald",
    logo: "/sponsor_planetargon.png",
    url: "https://www.planetargon.com/",
  },
  cactus: {
    id: "cactus",
    name: "Cactus",
    tier: "Emerald",
    logo: "/sponsor_cactus.png",
    url: "https://oncactus.com",
  },
  visuality: {
    id: "visuality",
    name: "Visuality",
    tier: "Emerald",
    logo: "/sponsor_visuality.png",
    url: "https://www.visuality.pl/",
  },
  ubicloud: {
    id: "ubicloud",
    name: "Ubicloud",
    tier: "Emerald",
    logo: "/sponsor_ubicloud.png",
    url: "https://ubicloud.com",
  },
  uscreen: {
    id: "uscreen",
    name: "Uscreen",
    tier: "Emerald",
    logo: "/sponsor_uscreen.png",
    url: "https://www.uscreen.tv/",
  },
  superconductor: {
    id: "superconductor",
    name: "Superconductor",
    tier: "Emerald",
    logo: "/sponsor_superconductor.png",
    url: "https://www.superconductor.dev/",
  },
  companycam: {
    id: "companycam",
    name: "CompanyCam",
    tier: "Emerald",
    logo: "/sponsor_companycam.png",
    url: "https://www.companycam.com/",
  },
  wyeworks: {
    id: "wyeworks",
    name: "Wyeworks",
    tier: "Emerald",
    logo: "/sponsor_wyeworks.png",
    url: "https://www.wyeworks.com/",
  },
  beyondfinance: {
    id: "beyondfinance",
    name: "Beyond Finance",
    tier: "Emerald",
    logo: "/sponsor_beyondfinance.png",
    url: "https://www.beyondfinance.com/",
  },
  binti: {
    id: "binti",
    name: "Binti",
    tier: "Emerald",
    logo: "/sponsor_binti.png",
    url: "https://binti.com",
  },
  saeloun: {
    id: "saeloun",
    name: "Saeloun",
    tier: "Emerald",
    logo: "/sponsor_saeloun.png",
    url: "https://www.saeloun.com/",
  },
  tidewave: {
    id: "tidewave",
    name: "Tidewave AI",
    tier: "Travel",
    logo: "/sponsor_tidewave.png",
    url: "https://tidewave.ai",
  },
  hackclub: {
    id: "hackclub",
    name: "Hack Club",
    tier: "Travel",
    logo: "/sponsor_hackclub.png",
    url: "https://hackclub.com",
  },
  ezcater: {
    id: "ezcater",
    name: "ezCater",
    tier: "Travel",
    logo: "/sponsor_ezcater.png",
    url: "https://ezcater.com",
  },
  mux: {
    id: "mux",
    name: "Mux",
    tier: "Post Production",
    logo: "/sponsor_mux.png",
    url: "https://mux.com",
  },
  persona: {
    id: "persona",
    name: "Persona",
    tier: "Community",
    logo: "/host_persona.png",
    url: "https://withpersona.com",
  },
  whop: {
    id: "whop",
    name: "Whop",
    tier: "Community",
    logo: "/startup_whop.avif",
    url: "https://whop.com",
  },
};

// Special organizers
export const organizers = {
  "evil-martians": {
    id: "evil-martians",
    name: "Evil Martians",
    logo: "/evilmartians.png",
    url: "https://evilmartians.com",
  },
};

// Helper functions
export function getSponsorsByTier(tierName) {
  return Object.values(sponsors).filter((sponsor) => sponsor.tier === tierName);
}

export function getAllSponsors() {
  return Object.values(sponsors);
}

// The sponsors whose jobs /jobs pins to the top. 2026: Emerald and up, which
// counts the Ruby-priced Coffee, Passport and Speaker Dinner tiers. Community,
// Travel and Media do not qualify a company for the board (CLAUDE.md,
// "Inclusion policy"). 2027: every tier whose package includes job board
// postings (Pickaxe, Ruby, Emerald), from the day the sponsor is added to
// `sponsors2027`. Read from the yearly tiers on purpose: a job's sponsorId
// points into the 2025 `sponsors` archive, so it says nothing about this year.
const NOT_JOB_BOARD_TIERS = ["Community Sponsor", "Travel Sponsors", "Media Sponsors"];
const JOB_BOARD_TIERS_2027 = sponsorTiers2027
  .filter((t) => t.benefits.some((b) => /job board posting/i.test(b)))
  .map((t) => t.name);
const unknown2027 = sponsors2027.filter((s) => !sponsorTiers2027.some((t) => t.name === s.tier));
if (unknown2027.length)
  throw new Error(`sponsors2027: unknown tier for ${unknown2027.map((s) => `${s.name} (${s.tier})`).join(", ")}`);
const jobBoardSponsorNames = [
  ...conference2026SponsorTiers
    .filter((t) => !NOT_JOB_BOARD_TIERS.includes(t.tier))
    .flatMap((t) => t.sponsors.map((s) => s.name)),
  ...sponsors2027.filter((s) => JOB_BOARD_TIERS_2027.includes(s.tier)).map((s) => s.name),
].map((n) => n.toLowerCase());
export function isJobBoardSponsor(companyName) {
  const n = (companyName ?? "").toLowerCase();
  return jobBoardSponsorNames.some((s) => n === s || n.startsWith(`${s} `));
}

export function getSponsor(sponsorId) {
  return sponsors[sponsorId];
}

export function getSponsorTier(tierName) {
  return sponsorTiers.find((tier) => tier.name === tierName);
}

export function getSponsorsGroupedByTier() {
  const tiers = {};

  // Initialize tiers with empty arrays
  sponsorTiers.forEach((tier) => {
    tiers[tier.name] = {
      name: tier.name,
      sponsors: [],
    };
  });

  // Group sponsors by tier
  Object.values(sponsors).forEach((sponsor) => {
    if (tiers[sponsor.tier]) {
      tiers[sponsor.tier].sponsors.push(sponsor);
    }
  });

  // Return as array for easier iteration
  return Object.values(tiers).filter((tier) => tier.sponsors.length > 0);
}

// Convert sponsors to the format expected by the sponsors page (flat array)
export function getSponsorsForSponsorsPage() {
  return Object.values(sponsors).map((sponsor) => ({
    name: sponsor.name,
    tier: sponsor.tier,
    logo: sponsor.logo,
    url: sponsor.url,
  }));
}

// Convert sponsors to the format expected by the Sponsors component (grouped by tier)
export function getSponsorsForComponent() {
  return getSponsorsGroupedByTier().map((tier) => ({
    name: tier.name,
    sponsors: tier.sponsors.map((sponsor) => ({
      name: sponsor.displayName || sponsor.name,
      logo: sponsor.logo,
      url: sponsor.url,
    })),
  }));
}
