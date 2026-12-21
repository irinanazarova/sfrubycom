export const jobs = {
  "staff-engineer-planetscale": {
    id: "staff-engineer-planetscale",
    title: "Staff Software Engineer",
    sponsorId: "planetscale",
    location: "Remote (US)",
    type: "Full-time",
    salary: "$200K - $250K",
    description: "Builds the Rails control plane.",
    chips: ["Backend", "MySQL"],
    url: "https://jobs.example.com/planetscale/1",
    postedDate: "2026-11-01",
  },
  "engineer-unicorn": {
    id: "engineer-unicorn",
    title: "Software Engineer, Early Career",
    startupId: "unicorn_co",
    location: "San Francisco, CA",
    type: "Full-time",
    description: "Ships payments features.",
    chips: ["Fullstack", "Mentorship"],
    url: "https://jobs.example.com/unicorn/2",
    postedDate: "2026-10-01",
  },
  "rails-engineer-hudu": {
    id: "rails-engineer-hudu",
    title: "Full Stack Rails Engineer",
    companyId: "hudu",
    companyName: "Hudu",
    companyLogo: "/host_railsco.jpeg",
    location: "Remote (US)",
    type: "Full-time",
    salary: "$100K - $120K",
    description: "Lays the foundations for new features.",
    chips: ["Fullstack", "Hotwire"],
    url: "https://jobs.example.com/hudu/3",
    postedDate: "2026-11-18",
    entryLevel: false,
    featured: true,
  },
  // Hudu sponsors nothing yet.

  /* ─────────────
   * OUT OF ICP SCOPE — roles outside the board's scope.
   *
   * Outside the US:
   *   Fin (Intercom) — Senior Product Engineer, Dublin
   *     https://jobs.example.com/fin/10
   * ───────────── */

  /* ─────────────
   * PENDING SPONSORSHIP — held until the company sponsors or hosts.
   *
   * Added December 16, 2026
   *   Fleetio (Series D, $450M) — remote US
   *     Senior Product Engineer, Parts — Rails and Postgres — https://jobs.example.com/fleetio/11
   *   Neuralink (Series E)
   *     SWE, Robot Manufacturing — South SF
   *     https://jobs.example.com/neuralink/12
   *     Duplicate of a live role — https://jobs.example.com/planetscale/1
   * ───────────── */

  /* ─────────────
   * ARCHIVED — closed listings
   *
   * ── November 3, 2026 audit ──
   * Gusto — both roles are 404s on Greenhouse.
   * "staff-engineer-gusto": { url: "https://jobs.example.com/gusto/13", postedDate: "2026-09-04" },
   * "engineer-gusto": {
   *   url: "https://jobs.example.com/gusto/14",
   *   postedDate: "2026-10-25",
   * },
   */

  /* ---- September 4, 2026 audit ---- */
  // fullstack-engineer-reset: Reset - Ashby board is empty
  //   "fullstack-engineer-reset": {
  //     id: "fullstack-engineer-reset",
  //     title: "Full Stack Engineer",
  //     companyName: "Reset",
  //     description:
  //       "Builds earned-wage access.",
  //     url: "https://jobs.example.com/reset/15",
  //     postedDate: "2026-04-28",
  //   },
  // engineer-patch: Patch - Ashby closed
  //   url: "https://jobs.example.com/patch/16", postedDate: "2026-04-28"
  // staff-engineer-planetscale: PlanetScale - a live job keeps its slug
  //   url: "https://jobs.example.com/planetscale/17", postedDate: "2026-04-28"
};
