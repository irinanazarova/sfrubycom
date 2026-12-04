// Meetup hosts - companies that open their doors to the Ruby community
export const hosts = {
  ycombinator: {
    id: "ycombinator",
    name: "Y Combinator",
    logo: "/host_ycombinator.png",
    url: "https://www.ycombinator.com",
    summary:
      "The startup accelerator behind Airbnb, Stripe, Coinbase, and thousands more.",
    rubyConnection:
      "Every YC batch runs through Rails — applications, Bookface, office hours, all of it",
    tag: "Built with Rails",
    founded: "2005",
    founders: "Paul Graham, Jessica Livingston, Trevor Blackwell, Robert Morris",
    leadership: "Garry Tan, President & CEO (since 2023)",
    product:
      "The world's most successful startup accelerator. Twice a year, YC invests $500K in a batch of startups, provides 3 months of intensive mentorship, and culminates in Demo Day — where founders pitch to a room of top investors. Alumni include Airbnb, Stripe, Dropbox, Coinbase, DoorDash, Instacart, and 5,000+ other companies worth over $600B combined.",
    history:
      "Paul Graham launched YC in Cambridge in 2005 with the radical idea of funding hackers, not MBAs. The first batch was 8 startups including Reddit and Loopt. YC moved to Mountain View, then San Francisco, growing from funding a handful of startups to 400+ per batch. Sam Altman took over as president in 2014, scaling the program massively before departing to lead OpenAI. Garry Tan, a former YC partner who had built Bookface and the Demo Day website, returned as President & CEO in January 2023.",
    rubyEcosystem:
      "YC's internal platform — from the application system to Bookface (their private social network for founders) to batch management — runs on Rails, React, and Postgres, maintained by a team of about 15 full-stack engineers. Many of the most iconic Rails startups in the world got their start at YC. YC keeps all their Ruby code proprietary, but their commitment to Rails as the backbone of a $600B+ accelerator speaks for itself.",
    rubySource: {
      url: "https://www.ycombinator.com/software",
      label: "Y Combinator: Software at YC (Rails, React, Postgres)",
    },
  },
  github: {
    id: "github",
    name: "GitHub",
    logo: "/host_github.png",
    url: "https://github.com",
    summary:
      "Where the world builds software. Home to 100M+ developers and virtually every open-source project.",
    rubyConnection:
      "~2M lines of Rails. 1,000+ engineers. Deploys 20x/day. Upgrades Rails every week",
    tag: "Built with Rails",
    founded: "2008",
    founders: "Tom Preston-Werner, Chris Wanstrath, PJ Hyett, Scott Chacon",
    leadership: "Now part of Microsoft's CoreAI division (since 2025, after CEO Thomas Dohmke's departure)",
    product:
      "The world's largest source code host and developer platform. Over 100 million developers use GitHub to collaborate on software. Features include pull requests, code review, Actions (CI/CD), Packages, Codespaces, and Copilot — the AI pair programmer. Acquired by Microsoft for $7.5B in 2018.",
    history:
      "Chris Wanstrath and PJ Hyett started GitHub in 2007 as a weekend project to make Git easier to use. Tom Preston-Werner joined as the technical visionary. They launched in 2008 and grew entirely through word-of-mouth — by 2013 they had 3M users without a single salesperson. GitHub defined the modern open source workflow: fork, branch, pull request, merge. Microsoft acquired GitHub for $7.5B in 2018. Thomas Dohmke served as CEO from 2021 until departing at the end of 2025.",
    rubyEcosystem:
      "GitHub is the largest Rails application in the world — nearly 2 million lines of Ruby. The team upgrades Rails every single week. GitHub has contributed massively to the Ruby ecosystem with 30+ open-source Ruby repos. Tom Preston-Werner created Jekyll.",
    rubySource: {
      url: "https://github.blog/engineering/architecture-optimization/building-github-with-ruby-and-rails/",
      label: "The GitHub Blog: Building GitHub with Ruby and Rails",
    },
    openSource: [
      { name: "Linguist", url: "https://github.com/github-linguist/linguist", desc: "Language detection powering every GitHub repo (13K+ stars)" },
      { name: "Scientist", url: "https://github.com/github/scientist", desc: "Safe refactoring pattern, ported to many languages (7.7K stars)" },
      { name: "ViewComponent", url: "https://github.com/ViewComponent/view_component", desc: "Reusable, testable view components for Rails (3.5K stars)" },
      { name: "secure_headers", url: "https://github.com/github/secure_headers", desc: "Security headers management for Rails apps (3.3K stars)" },
      { name: "gemoji", url: "https://github.com/github/gemoji", desc: "Emoji images and names (4.5K stars)" },
      { name: "rubocop-github", url: "https://github.com/github/rubocop-github", desc: "GitHub's RuboCop code style configuration" },
      { name: "markup", url: "https://github.com/github/markup", desc: "README rendering for Markdown, AsciiDoc, etc. (6K stars)" },
    ],
  },
  chime: {
    id: "chime",
    name: "Chime",
    logo: "/host_chime.png",
    url: "https://www.chime.com",
    sponsorId: "chime",
    summary:
      "America's most-loved neobank, reimagining banking with no hidden fees.",
    rubyConnection:
      "Massive Ruby on Rails monolith powering millions of financial transactions",
    tag: "Built with Rails",
    founded: "2012",
    founders: "Chris Britt, Ryan King",
    product:
      "A financial technology company offering fee-free mobile banking. Chime provides checking accounts, savings accounts, and a secured credit card — all with no monthly fees, no minimum balances, and no overdraft fees. Their SpotMe feature lets members overdraft up to $200 without charges. Chime is one of the largest neobanks in the US, valued at $25B.",
    history:
      "Chris Britt and Ryan King founded Chime in 2012 with a simple thesis: banking should be free and helpful, not extractive. They launched the Chime debit card in 2014, offering early direct deposit — a feature that became their main growth driver. The company reached a $25B valuation in 2021, making it one of the most valuable fintechs in the US.",
    rubyEcosystem:
      "Chime runs a massive Rails monolith that processes millions of financial transactions daily. In a domain where many companies reach for Java or Go, Chime has proven that Rails can handle high-stakes, high-throughput financial infrastructure at scale.",
    rubySource: {
      url: "https://medium.com/life-at-chime/increasing-application-performance-and-deep-diving-into-open-source-code-d1f0b1336bf0",
      label: "Life at Chime: performance and open source on Rails",
    },
    openSource: [
      { name: "sql_enum", url: "https://github.com/1debit/sql_enum", desc: "Native SQL enums for ActiveRecord (~3M downloads)" },
      { name: "rails-properties", url: "https://github.com/1debit/rails-properties", desc: "Rails properties (~2.8M downloads)" },
    ],
  },
  sentry: {
    id: "sentry",
    name: "Sentry",
    logo: "/host_sentry.png",
    url: "https://sentry.io",
    summary:
      "The developer-first error tracking and performance monitoring platform used by 100K+ organizations.",
    rubyConnection:
      "124M+ sentry-ruby gem downloads. First-class Rails tracing, profiling, and error tracking",
    tag: "Ruby SDK",
    founded: "2012",
    founders: "David Cramer, Chris Jennings",
    leadership: "Milin Desai, CEO. David Cramer (co-founder) serves as CPO",
    product:
      "Application monitoring that helps developers find and fix errors in real time. Sentry captures crashes, performance issues, and code-level details across every major platform — web, mobile, backend, and desktop. Used by 100K+ organizations including Disney, Microsoft, and Cloudflare. The platform is open-source at its core, with Sentry being one of the most successful open-core companies.",
    history:
      "David Cramer built the first version of Sentry in 2008 as a Django error logger called django-db-log. He open-sourced it, and it quickly gained traction across language communities. In 2012, Cramer and Chris Jennings co-founded Functional Software (later renamed Sentry) to build a hosted version. Sentry has since raised $217M and grown to support every major programming language, while keeping the core product open source. Milin Desai joined as CEO, with Cramer transitioning to Chief Product Officer.",
    rubyEcosystem:
      "Sentry's Ruby gems have over 400 million total downloads across the ecosystem. Their Ruby SDK team actively maintains first-class support for Rails with automatic error capturing, performance tracing, profiling, and Sidekiq integration. Sentry sponsors Ruby conferences and meetups worldwide.",
    rubySource: {
      url: "https://blog.sentry.io/sentry-ruby-sdk/",
      label: "Sentry: inside the sentry-ruby SDK",
    },
    openSource: [
      { name: "sentry-ruby", url: "https://github.com/getsentry/sentry-ruby", desc: "Core Ruby SDK + sentry-rails, sentry-sidekiq (124M+ downloads)" },
    ],
  },
  cisco: {
    id: "cisco",
    name: "Cisco Meraki",
    logo: "/host_cisco.png",
    url: "https://meraki.cisco.com",
    sponsorId: "cisco",
    summary:
      "Cloud-managed networking that powers enterprise IT worldwide, acquired by Cisco for $1.2B.",
    rubyConnection:
      "2M-line Rails monolith since 2007. Powers millions of devices across millions of networks",
    tag: "Built with Rails",
    founded: "2006",
    founders: "Sanjit Biswas, John Bicket, Hans Robertson",
    product:
      "Cloud-managed IT — networking, security, and IoT devices all controlled through a single web dashboard. Meraki's access points, switches, security appliances, cameras, and sensors are used in hundreds of thousands of locations worldwide. The entire fleet is managed through a centralized Rails dashboard.",
    history:
      "Founded at MIT in 2006, Meraki started as a research project to build low-cost mesh networking for developing countries. Sanjit Biswas and John Bicket pivoted to enterprise cloud-managed networking, raising early funding and growing quickly. Cisco acquired Meraki for $1.2B in 2012 — at the time one of the largest enterprise startup acquisitions. Today Meraki is one of Cisco's fastest-growing divisions, generating billions in annual revenue.",
    rubyEcosystem:
      "Meraki's 2-million-line Rails monolith has been running since 2007 — one of the oldest and largest Rails apps in the world. The dashboard that manages millions of network devices worldwide is pure Rails. Their SF engineering team regularly presents at Ruby meetups about scaling Rails in enterprise environments, and they're one of the largest employers of Rails engineers in the Bay Area.",
    rubySource: {
      url: "https://www.youtube.com/watch?v=C7SunETD9Ng",
      label: "Inside the 3rd largest Rails monolith in the world (Cisco Meraki)",
    },
  },
  newrelic: {
    id: "newrelic",
    name: "New Relic",
    logo: "/host_newrelic.png",
    url: "https://newrelic.com",
    summary:
      "Observability platform helping engineers monitor, debug, and optimize their entire stack.",
    rubyConnection:
      "Born in 2008 as a Rails-only APM. 176M+ newrelic_rpm gem downloads. Ruby built the observability industry",
    tag: "Built with Rails",
    founded: "2008",
    founders: "Lew Cirne",
    leadership: "Ashan Willy, CEO (since 2023, after the company was taken private)",
    product:
      "A full-stack observability platform for monitoring application performance, infrastructure, logs, and user experience. New Relic collects telemetry data from applications and infrastructure, providing real-time insights and alerting. The company went public in 2014 (NYSE: NEWR) and was taken private by Francisco Partners and TPG for $6.5B in 2023.",
    history:
      "Lew Cirne founded New Relic in 2008, having previously built Wily Technology (Java APM, sold to CA for $375M). New Relic started as a Ruby-only APM tool — the newrelic_rpm gem was one of the first production monitoring tools for Rails. The name \"New Relic\" is an anagram of Lew Cirne. The company rode the Rails wave to early success, then expanded to support every major language. IPO'd in 2014, taken private in 2023 for $6.5B. Ashan Willy took over as CEO.",
    rubyEcosystem:
      "New Relic didn't just use Ruby — it helped create the entire APM industry from within the Ruby ecosystem. The newrelic_rpm gem has over 176 million downloads, making it one of the most downloaded Ruby gems of all time. Their Ruby agent remains one of the most mature APM tools available, with deep Rails integration for ActiveRecord, ActionController, and background jobs.",
    rubySource: {
      url: "https://techcrunch.com/2008/11/12/new-relic-raises-6-million-for-rails-performance-monitoring/",
      label: "TechCrunch (2008): New Relic's Rails performance monitoring",
    },
    openSource: [
      { name: "newrelic-ruby-agent", url: "https://github.com/newrelic/newrelic-ruby-agent", desc: "Core APM agent for Ruby (176M+ downloads, 1.2K stars)" },
      { name: "centurion", url: "https://github.com/newrelic/centurion", desc: "Docker fleet deployment tool (1.7K stars, archived)" },
    ],
  },
  productboard: {
    id: "productboard",
    name: "Productboard",
    logo: "/host_productboard.png",
    url: "https://productboard.com",
    summary:
      "Product management platform helping teams build the right products, used by 5,000+ companies.",
    rubyConnection:
      "Rails monolith powers product decisions at Microsoft, Zendesk, and thousands of companies",
    tag: "Built with Rails",
    founded: "2014",
    founders: "Hubert Palan, Daniel Hejl",
    product:
      "A product management system that helps teams understand what customers need, prioritize what to build, and align everyone around the roadmap. Features include customer feedback aggregation, feature prioritization frameworks, and roadmap visualization. Used by 5,000+ companies including Microsoft, Zendesk, and UiPath. Raised $260M total funding at a $1.7B valuation.",
    history:
      "Hubert Palan, a Czech product manager frustrated with spreadsheet-based product planning, founded Productboard in 2014 with Daniel Hejl. They launched from Prague and quickly attracted Silicon Valley attention. The company raised multiple rounds — including a $125M Series D in 2022 — reaching unicorn status at $1.7B. Productboard has offices in San Francisco, Prague, and Dublin.",
    rubyEcosystem:
      "Productboard's core platform is a Rails monolith that serves thousands of companies. Their engineering team in San Francisco actively participates in the Ruby community, hosting meetups at their office and speaking about how they scale Rails for a complex, feature-rich SaaS product.",
    rubySource: {
      url: "https://www.productboard.com/blog/inside-productboards-platform-tribe/",
      label: "Productboard Engineering: inside our Rails monolith",
    },
  },
  figma: {
    id: "figma",
    name: "Figma",
    logo: "/host_figma.png",
    url: "https://figma.com",
    summary:
      "The collaborative design tool that redefined how teams create together.",
    rubyConnection:
      "Ruby monolith on Sinatra + ActiveRecord handles the majority of web requests. DB scaled 100x, kept the monolith",
    tag: "Built with Ruby",
    founded: "2012",
    founders: "Dylan Field, Evan Wallace",
    product:
      "A browser-based collaborative design platform that revolutionized how teams design together in real time. Figma replaced desktop tools like Sketch and Photoshop with a multiplayer editor that runs entirely in the browser using WebAssembly and WebGL. Features include design systems, prototyping, developer handoff, and FigJam (whiteboarding). Adobe attempted to acquire Figma for $20B in 2022 — the deal was called off in 2023 due to regulatory concerns.",
    history:
      "Dylan Field dropped out of Brown University in 2012 to start Figma, inspired by Google Docs' real-time collaboration. He teamed up with Evan Wallace, who had built WebGL graphics demos including a real-time water simulation. They spent 4 years in stealth, launching publicly in 2016. Figma grew explosively through word-of-mouth, becoming the default design tool at most tech companies by 2020. Adobe's $20B acquisition attempt in 2022 (later abandoned) validated Figma as one of the most valuable design companies ever built.",
    rubyEcosystem:
      "Figma is a fascinating Ruby story — while the design editor is built with C++/WebAssembly, the entire backend is a Ruby monolith running Sinatra and ActiveRecord (not Rails). This monolith handles authentication, file management, team collaboration, billing, and API requests. Figma's engineering team has written extensively about scaling this Ruby monolith. Internally they use forks of popular Ruby tools like Shopify's packwerk, Sorbet for type checking, and ci-queue for distributed testing — proving that Ruby isn't just for Rails.",
    rubySource: {
      url: "https://www.figma.com/blog/how-we-rolled-out-our-own-permissions-dsl-at-figma/",
      label: "Figma Engineering: our Ruby (Sinatra + ActiveRecord) monolith",
    },
  },
  intercom: {
    id: "intercom",
    name: "Fin",
    logo: "/host_fin.svg",
    url: "https://intercom.com",
    sponsorId: "intercom",
    summary:
      "Fin (formerly Intercom), the AI-first customer service company behind the Fin AI agent.",
    rubyConnection:
      "Ex-Intercom. 2M-line Rails majestic monolith, 100K+ tests per PR in 6 minutes",
    tag: "Built with Rails",
    founded: "2011",
    founders: "Eoghan McCabe, Des Traynor, Ciaran Lee, David Barrett",
    product:
      "An AI-first customer service platform combining a messenger, help center, bots, and a shared inbox. Its Fin AI agent resolves a large share of support conversations autonomously, and the customer service software still ships under the Intercom name. Used by 25,000+ businesses including Atlassian, Amazon, and Lyft.",
    history:
      "Four Irish co-founders (Eoghan McCabe, Des Traynor, Ciaran Lee, and David Barrett) started Intercom in California in 2011 to make internet business personal. The company grew into a unicorn, and Eoghan McCabe returned as CEO in 2022 to lead an AI-first pivot around the Fin AI agent. In May 2026 the company renamed itself Fin after that agent, keeping Intercom as the name of its customer service product. In June 2026, Salesforce agreed to acquire Fin for about $3.6 billion, a deal expected to close in Salesforce's fiscal 2027.",
    rubyEcosystem:
      "The company runs what it calls a 'majestic monolith,' a roughly 2-million-line Rails application, with CI running 100K+ tests per pull request in about 6 minutes. Its engineering team is one of the most vocal advocates for the Rails monolith architecture, and Rails has been at the core of the Fin and Intercom product since day one.",
    rubySource: {
      url: "https://www.intercom.com/blog/the-safety-of-speed-shipping-code-at-intercom/",
      label: "Intercom (now Fin): shipping code on a Rails monolith",
    },
    openSource: [
      { name: "intercom-rails", url: "https://github.com/intercom/intercom-rails", desc: "Install Intercom in a Rails app (287 stars)" },
      { name: "intercom-ruby", url: "https://github.com/intercom/intercom-ruby", desc: "Ruby bindings for the Intercom API (281 stars)" },
      { name: "hippie_csv", url: "https://github.com/intercom/hippie_csv", desc: "Tolerant, liberal CSV parsing (58 stars)" },
      { name: "state_of_the_nation", url: "https://github.com/intercom/state_of_the_nation", desc: "Model state over time with ActiveRecord (25 stars)" },
    ],
  },
  angellist: {
    id: "angellist",
    name: "AngelList",
    logo: "/host_angellist.png",
    url: "https://angellist.com",
    sponsorId: "angellist",
    summary:
      "The platform powering startup fundraising and venture capital, with $171B+ in assets under administration.",
    rubyConnection:
      "$171B in assets administered through a Rails modular monolith. Moved microservices back in",
    tag: "Built with Rails",
    founded: "2010",
    founders: "Naval Ravikant, Babak Nivi",
    leadership: "Avlok Kohli, CEO (since 2019). Naval Ravikant remains Chairman",
    product:
      "A platform that powers the startup ecosystem — from fundraising and fund management to equity compensation and recruiting. AngelList administers $171B+ in assets for venture funds, provides rolling funds and syndicates for investors, and powers equity management for thousands of startups. The platform has facilitated billions in startup investments.",
    history:
      "Naval Ravikant and Babak Nivi, who had previously co-created the influential Venture Hacks blog, launched AngelList in 2010 as a simple list connecting startups with angel investors. It evolved into a full platform for startup fundraising, then expanded into fund management, syndicates, and rolling funds. The company has since spun off into multiple entities: AngelList Venture (fund management) and Wellfound (formerly AngelList Talent). Avlok Kohli took over as CEO in 2019, transforming AngelList into a fintech infrastructure platform.",
    rubyEcosystem:
      "AngelList administers $171B in assets through a Rails modular monolith — one of the highest-stakes Rails applications in production. Their engineering team made the deliberate choice to consolidate microservices back into a monolith, and they've spoken publicly about the productivity gains.",
    rubySource: {
      url: "https://podcast.rubyonrails.org/2462975/episodes/17978596-alexander-stathis-scaling-a-modular-rails-monolith-at-angellist",
      label: "On Rails podcast: scaling a modular Rails monolith at AngelList",
    },
    openSource: [
      { name: "zaxcel", url: "https://github.com/angellist/zaxcel", desc: "Ruby DSL for building Excel spreadsheets (70 stars)" },
      { name: "boba", url: "https://github.com/angellist/boba", desc: "Custom Tapioca compilers for Sorbet type-checking (24 stars)" },
    ],
  },
  planetscale: {
    id: "planetscale",
    name: "PlanetScale",
    logo: "/host_planetscale.png",
    url: "https://planetscale.com",
    sponsorId: "planetscale",
    summary:
      "The serverless MySQL platform built on Vitess, the same technology scaling YouTube's database.",
    rubyConnection:
      "The database company runs on Rails — dashboard, API, and control plane all built with it",
    tag: "Built with Rails",
    founded: "2018",
    founders: "Jiten Vaidya, Sugu Sougoumarane",
    leadership: "Sam Lambert, CEO (since January 2026, previously VP Engineering at GitHub)",
    product:
      "A serverless MySQL database platform built on Vitess, the open-source database clustering system created at YouTube. PlanetScale offers branching workflows for databases (like Git for your schema), non-blocking schema changes, and horizontal scaling — all without downtime. The platform lets developers treat database changes with the same workflow as code changes.",
    history:
      "Jiten Vaidya and Sugu Sougoumarane, who worked on Vitess at YouTube, founded PlanetScale in 2018 to bring YouTube-scale database technology to every company. Vitess was originally built to scale YouTube's MySQL database when no existing solution could handle the load. PlanetScale raised $105M and launched their serverless database platform, pioneering the concept of database branching. Sam Lambert, formerly VP of Engineering at GitHub, took over as CEO in January 2026.",
    rubyEcosystem:
      "In a delightful twist, the database company runs on Rails. PlanetScale's dashboard, API, and control plane are all built with Ruby on Rails. PlanetScale also champions the Trilogy MySQL adapter (built by GitHub) for Rails apps.",
    rubySource: {
      url: "https://planetscale.com/blog/building-planetscale-with-planetscale",
      label: "PlanetScale: building the dashboard on a Rails API",
    },
    openSource: [
      { name: "fast_page", url: "https://github.com/planetscale/fast_page", desc: "Blazing fast ActiveRecord pagination with deferred joins (327 stars)" },
      { name: "planetscale_rails", url: "https://github.com/planetscale/planetscale_rails", desc: "Zero-downtime schema migrations for PlanetScale" },
      { name: "activerecord-sql_commenter", url: "https://github.com/planetscale/activerecord-sql_commenter", desc: "Google sqlcommenter-compatible Rails query logging" },
    ],
  },
  binti: {
    id: "binti",
    name: "Binti",
    logo: "/host_binti.png",
    url: "https://binti.com",
    sponsorId: "binti",
    summary:
      "Technology for child welfare agencies, helping get every child into a safe, loving home.",
    rubyConnection:
      "Rails app serves 47% of US foster children. 550+ agencies across 36 states",
    tag: "Built with Rails",
    founded: "2014",
    founders: "Felicia Curcuru",
    product:
      "A software platform for child welfare agencies that streamlines the foster care and adoption process. Binti digitizes paperwork, automates compliance, and helps caseworkers focus on children instead of bureaucracy. The platform serves 550+ agencies across 36 states, touching the lives of 47% of US foster children. By reducing administrative burden, Binti helps place children in safe, loving homes faster.",
    history:
      "Felicia Curcuru founded Binti in 2014 after volunteering as a Court Appointed Special Advocate (CASA) for foster youth in San Francisco. She witnessed a nine-year-old being placed in a group home due to a shortage of foster families — and saw how outdated paper-based processes slowed down placements. Binti (named after the Swahili word for 'daughter') started by digitizing the home study process, then expanded to cover the entire child welfare workflow. The company has grown to serve nearly half of all US foster children.",
    rubyEcosystem:
      "Binti's Rails application is one of the most impactful uses of Ruby in the world — it directly serves 47% of US foster children across 550+ agencies in 36 states. The platform handles sensitive, regulated workflows where reliability and data integrity are critical. Binti is a powerful example of Rails being used for mission-critical government technology that improves lives.",
    rubySource: {
      url: "https://www.rubyevents.org/talks/how-to-translate-your-rails-app-into-over-20-languages-and-why-you-should",
      label: "Binti: translating a Rails app into 20+ languages (talk)",
    },
  },
  persona: {
    id: "persona",
    name: "Persona",
    logo: "/host_persona_card.png",
    url: "https://withpersona.com",
    sponsorId: "persona",
    summary:
      "Humanizing online identity by helping companies verify that their users are who they say they are.",
    rubyConnection:
      "Rails powers identity verification across 200+ countries. High-stakes, regulated, mission-critical",
    tag: "Built with Rails",
    founded: "2018",
    founders: "Rick Song, Charles Yeh",
    product:
      "An identity verification platform that helps businesses confirm their users are who they say they are. Persona provides document verification, selfie checks, database lookups, and fraud detection in a single API. Used by companies like Square, Coursera, and BitPay to verify identities across 200+ countries. The platform handles the full identity lifecycle — from onboarding verification to ongoing monitoring.",
    history:
      "Rick Song and Charles Yeh founded Persona in 2018 after seeing how fragmented and painful identity verification was for businesses. Most companies were stitching together multiple vendors for document checks, database lookups, and fraud signals. Persona unified all of this into a single, customizable platform. The company raised over $400M — including a $200M Series D in 2025 — and is valued at $2B, making it one of the most valuable identity companies in the world.",
    rubyEcosystem:
      "Persona's Rails application powers identity verification across 200+ countries — handling government IDs, biometric checks, and sensitive personal data in a highly regulated environment. Ruby Central featured Persona as a spotlight on scaling high-stakes identity systems with Rails. Their SF engineering team actively hosts and participates in Ruby meetups.",
    rubySource: {
      url: "https://rubycentral.org/news/company-spotlight-how-persona-scales-high-stakes-identity-systems-with-rails/",
      label: "Ruby Central: how Persona scales identity systems with Rails",
    },
    openSource: [
      { name: "arctic", url: "https://github.com/persona-id/arctic", desc: "Frozen, deduplicated environment variable access (18 stars)" },
    ],
  },
  academia: {
    id: "academia",
    name: "Academia.edu",
    logo: "/host_academia.png",
    url: "https://academia.edu",
    summary:
      "The platform where 270M+ academics share research papers and connect with scholars worldwide.",
    rubyConnection:
      "Rails since 2008. 270M users, 55M research papers. 18 years and still shipping",
    tag: "Built with Rails",
    founded: "2008",
    founders: "Richard Price",
    product:
      "An academic social networking platform where researchers share papers, follow other scholars' work, and track the impact of their research. With 270M+ users and 55M+ papers, Academia.edu is one of the largest platforms for academic collaboration. Features include paper sharing, analytics on who's reading your work, mentions tracking, and a recommendation engine for related research.",
    history:
      "Richard Price, an Oxford philosophy PhD, founded Academia.edu in 2008 with the mission of making academic research freely accessible. He believed that paywalled journals were slowing down scientific progress. The platform grew organically through academic networks — when one professor joined, their entire department often followed. By 2025, Academia.edu had reached 270M users, making it one of the largest academic platforms in the world alongside ResearchGate and Google Scholar.",
    rubyEcosystem:
      "Academia.edu has been running on Rails since 2008 — one of the longest-running Rails applications serving hundreds of millions of users. With 42 Ruby repos on GitHub, they've open-sourced several original gems. After 18 years, they're still shipping features on the same Rails codebase.",
    openSource: [
      { name: "dejunk", url: "https://github.com/academia-edu/dejunk", desc: "Detect keyboard mashing and junk data (18 stars)" },
      { name: "free_cite", url: "https://github.com/academia-edu/free_cite", desc: "Parse citations from plain text or HTML (12 stars)" },
      { name: "redis_locks", url: "https://github.com/academia-edu/redis_locks", desc: "Locking utilities for Ruby using Redis" },
      { name: "cached_counts", url: "https://github.com/academia-edu/cached_counts", desc: "Rails counter cache replacement using memcached" },
    ],
  },
  checkr: {
    id: "checkr",
    name: "Checkr",
    logo: "/host_checkr.png",
    url: "https://checkr.com",
    summary:
      "The API-first, AI-driven background check platform built for modern hiring and the gig economy.",
    rubyConnection:
      "Ruby + Sinatra monolith, dozens of Ruby and Go microservices. 30M+ checks a year",
    tag: "Built with Ruby",
    founded: "2014",
    founders: "Daniel Yanisse, Jonathan Perichon",
    leadership: "Daniel Yanisse, co-founder & CEO (since 2014)",
    product:
      "An API-first background and identity check platform. Checkr runs more than 30 million checks a year for companies like Uber, Lyft, Airbnb, DoorDash, Instacart, and Netflix, and has become core infrastructure for the gig economy. A Y Combinator alum (S14), it crossed $200M in revenue and turned profitable in 2021, and now leans heavily into AI for adjudication and catching identity fraud.",
    history:
      "Daniel Yanisse and Jonathan Perichon met building driver onboarding at delivery startup Deliv, where the slow, API-less background check process inspired Checkr. They launched through Y Combinator in 2014; an early $9M Series A brought Uber on as a flagship customer and revenue scaled fast. Checkr raised a $250M Series E in 2021 at a $4.6B valuation, reaching roughly $5B the following year. It remains private.",
    rubyEcosystem:
      "Checkr's core is a long-running Ruby monolith built on Sinatra, surrounded by dozens of supporting microservices written in Ruby and Go. Go handles the most performance-sensitive services, while the Sinatra monolith and its Ruby services carry much of the product surface. It's a genuinely polyglot shop and a strong example of Ruby running high-stakes infrastructure at scale for the gig economy.",
    rubySource: {
      url: "https://medium.com/checkr/international-expansion-and-multi-region-deployments-2dc49b7305b0",
      label: "Checkr Engineering on their Ruby/Sinatra monolith",
    },
    openSource: [
      { name: "checkr-ruby", url: "https://github.com/checkr/checkr-ruby", desc: "Official Ruby API bindings (the checkr-official gem)" },
      { name: "goodcheckr", url: "https://github.com/checkr/goodcheckr", desc: "Regexp-based customizable linter for enforcing conventions" },
    ],
  },
  gusto: {
    id: "gusto",
    name: "Gusto",
    logo: "/sponsor_gusto.png",
    url: "https://www.gusto.com",
    sponsorId: "gusto",
    summary:
      "Cloud payroll, benefits, and HR for hundreds of thousands of small and medium-sized businesses.",
    rubyConnection:
      "One of the largest Rails shops anywhere. Two Rails monoliths, 150M+ Sidekiq jobs a day",
    tag: "Built with Rails",
    founded: "2011",
    founders: "Josh Reeves, Tomer London, Edward Kim",
    leadership: "Joshua Reeves, co-founder & CEO",
    product:
      "A cloud platform that handles payroll, health benefits, workers' comp, and HR for more than 400,000 small and medium businesses. Gusto crossed $1B in revenue in early 2026 and was last valued around $9.3B. It launched in 2012 as ZenPayroll, then rebranded to Gusto in 2015 as it expanded past payroll into full-service benefits and HR.",
    history:
      "Josh Reeves, Tomer London, and Edward Kim founded the company as ZenPayroll, launching out of Y Combinator's W2012 batch with a then-record $6.1M seed round. The three set out to fix the payroll and tax-compliance pain they had felt firsthand as founders and as children of small-business owners. Gusto hit a $1B valuation in 2015, $3.8B in 2019, and roughly $9.3B by 2025 on about $718M raised. It remains private and is widely expected to head toward the public markets.",
    rubyEcosystem:
      "Gusto has run on Ruby on Rails since 2012 and is one of the most influential Rails-at-scale companies in the world. The platform is built as two large Rails monoliths plus many smaller apps talking over Kafka via the Karafka gem, with a GraphQL-fronted single-page frontend. Gusto is a leader in gradual monolith modularization, adopting Packwerk and building the surrounding rubyatscale toolchain, and it joined the Rails Foundation as a contributing member in December 2024. It hosts the SF Ruby meetup at its San Francisco office.",
    rubySource: {
      url: "https://rubyonrails.org/2024/12/11/gusto-joins-rails-foundation",
      label: "Gusto joins the Rails Foundation",
    },
    openSource: [
      { name: "packs", url: "https://github.com/rubyatscale/packs", desc: "A spec for an extensible Ruby packaging system (rubyatscale org)" },
      { name: "use_packs", url: "https://github.com/rubyatscale/use_packs", desc: "Create and maintain Packwerk packages" },
      { name: "pack_stats", url: "https://github.com/rubyatscale/pack_stats", desc: "Track modularization progress across a Packwerk app" },
      { name: "packwerk-extensions", url: "https://github.com/rubyatscale/packwerk-extensions", desc: "Extensions for enforcing Packwerk package boundaries" },
    ],
  },
  datadog: {
    id: "datadog",
    name: "Datadog",
    logo: "/host_datadog.png",
    url: "https://www.datadoghq.com",
    summary:
      "Observability and security for cloud applications: metrics, traces, logs, and profiles in one platform.",
    rubyConnection:
      "136M+ downloads of the Ruby tracer. Donates the observability behind RubyGems.org",
    tag: "Ruby SDK",
    founded: "2010",
    founders: "Olivier Pomel, Alexis Lê-Quôc",
    leadership: "Olivier Pomel, co-founder & CEO. Alexis Lê-Quôc, co-founder & CTO",
    product:
      "A monitoring platform that pulls metrics, distributed traces, logs, profiles, and security signals from every layer of a stack into one place. Roughly 32,700 customers as of the end of 2025, on $3.43B of revenue that year. Datadog is public on Nasdaq as DDOG and keeps an office in San Francisco.",
    history:
      "Olivier Pomel and Alexis Lê-Quôc met at Wireless Generation, where Pomel ran engineering as VP of Technology and Lê-Quôc ran the infrastructure as Director of Operations. They founded Datadog in New York in 2010 to give both sides one shared view of a running system. The name is a joke at their own expense: their old employer named production servers after dogs, and \"datadog 17\" was the Oracle database that doubled in size every year. Datadog IPO'd on Nasdaq in September 2019.",
    rubyEcosystem:
      "Datadog's Ruby SDKs are widely deployed across the Rails world: dogstatsd-ruby has 135M+ downloads, and the APM tracer has 136M+ across its ddtrace and datadog gem names. Datadog is also a Ruby Central infrastructure donor, providing the observability behind RubyGems.org, which runs the Datadog agent for real-time monitoring and vulnerability alerting. Its Ruby team works in the open on VM internals: Ivo Anjo keynoted RubyKaigi 2025 on low-level Ruby observability APIs and has landed profiler fixes in CRuby, and Benoit Daloze, the TruffleRuby lead and a Ruby core committer, works on the profiler there.",
    rubySource: {
      url: "https://rubycentral.org/news/ruby-centrals-infrastructure-improvements-for-rubygems-org/",
      label: "Ruby Central on Datadog monitoring for RubyGems.org",
    },
    openSource: [
      { name: "dd-trace-rb", url: "https://github.com/DataDog/dd-trace-rb", desc: "Ruby APM tracer and continuous profiler (the datadog gem, 136M+ downloads)" },
      { name: "dogstatsd-ruby", url: "https://github.com/DataDog/dogstatsd-ruby", desc: "Ruby client for DogStatsD metrics (135M+ downloads)" },
      { name: "datadog-ci-rb", url: "https://github.com/DataDog/datadog-ci-rb", desc: "Test visibility for Ruby test suites (34M+ downloads)" },
      { name: "gvl-tracing", url: "https://github.com/ivoanjo/gvl-tracing", desc: "Trace Global VM Lock contention in a Ruby app (by Datadog's Ivo Anjo)" },
    ],
  },
  evilmartians: {
    id: "evilmartians",
    name: "Evil Martians",
    logo: "/host_evilmartians.png",
    url: "https://evilmartians.com",
    summary:
      "Product development consultancy and open-source powerhouse behind 100+ developer tools used by millions.",
    rubyConnection:
      "100+ open-source projects. Hundreds of millions of gem downloads. test-prof, AnyCable, imgproxy, action_policy, and many more",
    tag: "Built with Rails",
    founded: "2006",
    founders: "Alexander Tishchenko, Yaroslav Markin",
    leadership: "Irina Nazarova, CEO. Organizer of the SF Ruby community",
    product:
      "A product development consultancy that works with growth-stage startups, transforming them into market leaders. Evil Martians works with ~40 startups per year — 65% of their client companies raise capital within 1-3 years. Two clients (Teleport and Tines) reached unicorn status with Martians on their teams. Beyond consulting, they build commercial open-source products: imgproxy (image processing server, 10.5K stars) and AnyCable (real-time WebSocket server for Rails). A remote-first team of ~50 with offices in San Francisco, Lisbon, and Osaka.",
    history:
      "Alexander Tishchenko and Yaroslav Markin co-founded Evil Martians in 2006. The company grew into one of the most respected Ruby consultancies in the world, known equally for shipping client products and building open-source tools. Irina Nazarova, a former C++ engineer and JP Morgan analyst, rose from account manager to CFO to CEO — and founded the SF Ruby community along the way. The Martian Chronicles blog reaches 500K+ developers/year. Notable clients include bolt.new/StackBlitz (scaled to $40M+ ARR in 5 months), Tines (reached unicorn at $1.1B), Whop, Doximity, and BetterUp.",
    rubyEcosystem:
      "Evil Martians is arguably the single most prolific contributor to the Ruby/Rails open-source ecosystem. They maintain 100+ projects with combined hundreds of millions of gem downloads. Their team includes Vladimir Dementyev (palkan) — creator of AnyCable, TestProf, Action Policy, and author of \"Layered Design for Ruby on Rails Applications\" — and Andrey Sitnik, whose JavaScript tools (PostCSS, Autoprefixer, Nano ID) account for 0.7% of all npm downloads.",
    rubySource: {
      url: "https://evilmartians.com/services/ruby-on-rails-consulting",
      label: "Evil Martians: Ruby on Rails consulting",
    },
    openSource: [
      { name: "test-prof", url: "https://github.com/test-prof/test-prof", desc: "Ruby test profiling toolkit (2K stars, 72M+ downloads)" },
      { name: "AnyCable", url: "https://github.com/anycable/anycable", desc: "Real-time WebSocket server for Rails (2.3K stars)" },
      { name: "imgproxy", url: "https://github.com/imgproxy/imgproxy", desc: "On-the-fly image processing server (10.5K stars)" },
      { name: "action_policy", url: "https://github.com/palkan/action_policy", desc: "Authorization framework for Ruby/Rails (1.5K stars, 6M+ downloads)" },
      { name: "logidze", url: "https://github.com/palkan/logidze", desc: "PostgreSQL JSONB-based model change tracking (1.7K stars)" },
      { name: "anyway_config", url: "https://github.com/palkan/anyway_config", desc: "Configuration library for Ruby gems and apps (29M+ downloads)" },
      { name: "lefthook", url: "https://github.com/evilmartians/lefthook", desc: "Git hooks manager (7.7K stars)" },
      { name: "overmind", url: "https://github.com/DarthSim/overmind", desc: "Procfile-based process manager with tmux (3.5K stars)" },
      { name: "store_model", url: "https://github.com/DmitryTsepelev/store_model", desc: "JSON-backed attributes as ActiveRecord models (1.2K stars, 4.9M downloads)" },
      { name: "isolator", url: "https://github.com/palkan/isolator", desc: "Detect non-atomic interactions in DB transactions (1.1K stars)" },
    ],
  },
  mux: {
    id: "mux",
    name: "Mux",
    logo: "/sponsor_mux.svg",
    url: "https://www.mux.com",
    summary:
      "Video infrastructure for developers: one API to upload, encode, stream, and analyze video.",
    rubyConnection:
      "Official mux_ruby gem, 1.27M downloads. CEO Jon Dahl ran a Rails shop and spoke at RubyConf and RailsConf",
    tag: "Ruby SDK",
    founded: "2016",
    founders: "Jon Dahl, Steve Heffernan, Matt McClure, Adam Brown",
    leadership: "Jon Dahl, co-founder & CEO. Adam Brown, co-founder & CTO",
    product:
      "An API for live and on-demand video: Mux Video encodes, stores, and streams it, Mux Data measures playback quality and engagement, and Mux Player embeds it in a web app. Customers include Patreon, Substack, Shopify, Paramount, Vercel, and Dropbox, and HubSpot runs video for 170,000+ of its own customers on Mux.",
    history:
      "Jon Dahl and Steve Heffernan co-founded Zencoder, a cloud video encoding service, in 2010, the same year Heffernan created Video.js, the open-source HTML5 player. Brightcove bought Zencoder in 2012. In 2016 the two started Mux with Brightcove alumni Matt McClure and Adam Brown, went through Y Combinator's Winter 2016 batch, and launched with video performance analytics, opening the video API in late 2017. A $37M Series C in 2020 and a $105M Series D led by Coatue in 2021 valued Mux at more than $1B.",
    rubyEcosystem:
      "Mux's own backend runs on Elixir and Go with a React frontend. Ruby teams reach it through mux_ruby, the official gem generated from Mux's OpenAPI spec, which wraps assets, live streams, and Mux Data queries. The Ruby roots go back to the founders: before Zencoder, Jon Dahl ran a Ruby on Rails development shop and blogged at railspikes.com, and he spoke at RubyConf 2010 and 2011 and RailsConf 2013. Mux sponsored the SF Ruby Conference in 2025 and 2026, and in November 2026 opened its office at 585 Market St for Rails Girls and SF Ruby 2026 Wrapped.",
    rubySource: {
      url: "https://www.mux.com/docs/integrations/mux-ruby-sdk",
      label: "Mux docs: the Ruby SDK",
    },
    openSource: [
      { name: "mux-ruby", url: "https://github.com/muxinc/mux-ruby", desc: "Official Ruby SDK for Mux Video and Mux Data (the mux_ruby gem, 1.27M downloads)" },
    ],
  },
  coderabbit: {
    id: "coderabbit",
    name: "CodeRabbit",
    logo: "/sponsor_coderabbit.svg",
    url: "https://www.coderabbit.ai",
    summary:
      "AI code review for pull requests on GitHub and GitLab, used by 17,000+ customers.",
    rubyConnection:
      "Reviews Ruby pull requests with RuboCop and Brakeman built in. Free for open source",
    tag: "Community host",
    founded: "2023",
    founders: "Harjot Gill, Gur Singh",
    leadership: "Harjot Gill, co-founder & CEO",
    product:
      "An AI reviewer that installs on GitHub and GitLab, reads each pull request with the context of the whole codebase, and comments within minutes, alongside the results of the linters and security scanners it runs. It handles more than 2 million reviews a week for customers including NVIDIA, BMW, Adyen, and Indeed. The product line now spans Review, Triage, Explain, Secure, Verify, and Agent, which CodeRabbit groups as Agentic Change Management.",
    history:
      "Harjot Gill sold his first startup, Netsil, to Nutanix in 2018, then ran FluxNinja, an observability startup that CodeRabbit later acquired. He started CodeRabbit in early 2023 with Gur Singh, who had led engineering and product teams at Alegeus. Its first users came from Japan, where developers wrote 50+ articles about it on Zenn. A $16M Series A led by CRV came in 2024, a $60M Series B led by Scale Venture Partners in 2025, and a $143M Series C co-led by Atomico and Smash Capital in August 2026 at a $1.5B valuation.",
    rubyEcosystem:
      "CodeRabbit's own product is TypeScript and Node.js, and it ships no Ruby SDK. Its Ruby connection is the code it reads: on a Ruby pull request it runs RuboCop in a locked-down sandbox and Brakeman on the Gemfile, .rb, and .erb files, then folds their findings into the review. Reviews are free for open-source projects, and the company has committed $10M+ over 12 months to keep them free. CodeRabbit sponsored the 2026 SF Ruby Conference speaker dinner and hosted the speakers and friends evening on Nov 10, 2026.",
    rubySource: {
      url: "https://docs.coderabbit.ai/tools/brakeman",
      label: "CodeRabbit docs: Brakeman on Rails pull requests",
    },
  },
  gitbutler: {
    id: "gitbutler",
    name: "GitButler",
    logo: "/sponsor_gitbutler.png",
    url: "https://gitbutler.com",
    summary:
      "A Git client for working on several branches at once, built by a GitHub co-founder for developers and their coding agents.",
    rubyConnection:
      "CEO Scott Chacon wrote the git gem (216M+ downloads) and co-wrote Grit. 14 Ruby conference talks",
    tag: "Community host",
    founded: "2023",
    founders: "Scott Chacon, Kiril Videlov",
    leadership: "Scott Chacon, co-founder & CEO. Kiril Videlov, co-founder & CTO",
    product:
      "A desktop Git client and a CLI, but, that run several branches side by side in one working directory and stack branches on top of each other. The client is written in Rust with Tauri and Svelte, and its source is public under the Functional Source License (FSL-1.1-MIT), with 22K+ GitHub stars. GitButler now builds for AI coding agents too, with agent-specific commands and a Claude Code plugin.",
    history:
      "Scott Chacon co-founded GitHub, wrote the book Pro Git, and later co-founded the language-learning startup Chatterbug. He started GitButler in 2023 with Kiril Videlov, a YC alum who became CTO, and the company hires in Berlin and San Francisco. In April 2026 GitButler raised a $17M Series A led by a16z, with seed investors Fly Ventures and A Capital following on.",
    rubyEcosystem:
      "GitButler itself has no Ruby: the client is Rust, TypeScript, and Svelte, and its backend job posting asks for Rust, Go, or TypeScript. The Ruby connection is its CEO. Scott Chacon wrote the git gem, which Ruby apps still use to drive Git, co-wrote the Grit library with Tom Preston-Werner, and gave 14 talks at Ruby events, from \"Using Git in Ruby Applications\" at RubyConf 2008 to EuRuKo 2023. GitButler sponsored the 2025 SF Ruby Conference and hosted its afterparty at San Francisco Brewing Co. on Nov 20, 2025.",
    rubySource: {
      url: "https://rubygems.org/gems/git",
      label: "RubyGems: the git gem, by Scott Chacon and others",
    },
    openSource: [
      { name: "ruby-git", url: "https://github.com/ruby-git/ruby-git", desc: "The git gem: read and write Git repos from Ruby (written by co-founder Scott Chacon, 216M+ downloads)" },
      { name: "grit", url: "https://github.com/mojombo/grit", desc: "Object-oriented Git access in Ruby, by Tom Preston-Werner and Scott Chacon (no longer maintained)" },
    ],
  },
};

export function getAllHosts() {
  return Object.values(hosts);
}

export function getHost(hostId) {
  return hosts[hostId];
}
