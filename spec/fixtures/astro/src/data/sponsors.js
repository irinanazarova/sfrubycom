export const conference2026OrganizerTier = {
  tier: "Organizers",
  size: "xl",
  shareRow: true,
  headingClass: "text-ruby-600",
  sponsors: [{ name: "Evil Martians", logo: "/missing.png", url: "https://evilmartians.com/", tallLockup: true }],
};

export const conference2026SponsorTiers = [
  {
    tier: "Pickaxe Sponsor",
    size: "xl",
    shareRow: true,
    headingClass: "text-ruby-600",
    sponsors: [{ name: "Buildkite", logo: "/startup_unicorn.jpeg", tickerLogo: "/startup_vector.svg", url: "https://buildkite.com/", wideLockup: true }],
  },
  {
    tier: "Community Sponsor",
    size: "md",
    headingClass: "text-indigo-500",
    sponsors: [{ name: "Ruby Central", logo: "/missing.png", url: "https://rubycentral.org/" }],
  },
];

export const sponsors = {
  planetscale: { id: "planetscale", name: "PlanetScale", tier: "Pickaxe ⛏️", logo: "/startup_vector.svg", url: "https://planetscale.com/" },
  intercom: { id: "intercom", name: "Avo", tier: "Ruby", logo: "/missing.png", url: "https://intercom.com" },
  chime: { id: "chime", name: "Chime", tier: "Pickaxe ⛏️", logo: "/missing.png", url: "https://www.chime.com" },
};

export const sponsorTiers = [
  { name: "Emerald", price: "$3,000", description: "Strong presence", benefits: ["Social media recognition"], available: 18, claimed: 14, stripelink: "https://buy.stripe.com/emerald", active: true },
  { name: "Pickaxe ⛏️", price: "$15,000", description: "Premier sponsorship", benefits: ["Premium exhibition space"], available: 5, claimed: 3, stripelink: "", active: false },
  { name: "Reception", price: "Special", description: "The evening reception", benefits: ["Exclusive branding"], available: 1, claimed: 1, active: false },
];
