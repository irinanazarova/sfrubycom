// Job postings data
import { getSponsor } from "./sponsors.js";
import { getStartup } from "./startups.js";

export const jobs = {
  "full-stack-rails-engineer-hudu": {
    id: "full-stack-rails-engineer-hudu",
    title: "Full Stack Rails Engineer",
    companyId: "hudu",
    companyName: "Hudu",
    location: "Remote (US)",
    type: "Full-time",
    salary: "$100K - $120K",
    description:
      "Hudu builds documentation software for IT teams and managed service providers, on Rails and Hotwire. This engineer lays the foundations for new capabilities, from data model and background jobs to the Turbo interface. Asks for 4+ years of Rails.",
    chips: ["Fullstack", "Hotwire", "Founding role"],
    url: "https://jobs.ashbyhq.com/hudu/d7176ac7-6324-4ad9-8c17-f37f6b4484fe",
    postedDate: "2026-11-18",
  },
  "product-engineer-applications-operations-ycombinator": {
    id: "product-engineer-applications-operations-ycombinator",
    title: "Product Engineer, Applications Operations",
    companyId: "ycombinator",
    companyName: "Y Combinator",
    companyLogo: "/host_ycombinator.png",
    location: "San Francisco Bay Area",
    type: "Full-time",
    salary: "$250K - $500K",
    description:
      "Y Combinator runs its products on Rails, React and Postgres. This engineer builds the admissions pipeline, the events platform behind Demo Day and office hours, and LLM tools that automate admissions work, and makes the product and UI decisions without PMs or designers. Base pay comes with profit-sharing. Y Combinator hosts SF Ruby meetups.",
    chips: ["Fullstack", "Product Eng", "AI/ML", "React", "PostgreSQL"],
    url: "https://jobs.ashbyhq.com/ycombinator/b3ca026e-aae8-45dc-a621-df1d7eb1945d",
    postedDate: "2026-11-01",
  },
  "investment-associate-product-engineer-ycombinator": {
    id: "investment-associate-product-engineer-ycombinator",
    title: "Investment Associate & Product Engineer",
    companyId: "ycombinator",
    companyName: "Y Combinator",
    companyLogo: "/host_ycombinator.png",
    location: "San Francisco Bay Area",
    type: "Full-time",
    salary: "$250K - $500K",
    description:
      "This engineer writes production code for much of the week, building internal and founder-facing tools at Y Combinator, and also evaluates post-batch companies, reviews data rooms and writes memos for partners. YC's products run on Rails, React and Postgres, and Rails experience helps without being required. Base pay comes with profit-sharing. Y Combinator hosts SF Ruby meetups.",
    chips: ["Fullstack", "Product Eng", "React", "PostgreSQL"],
    url: "https://jobs.ashbyhq.com/ycombinator/d8181870-1652-4436-b7c7-b3b44115fd70",
    postedDate: "2026-11-01",
  },
  "product-engineer-bookface-ycombinator": {
    id: "product-engineer-bookface-ycombinator",
    title: "Product Engineer, Bookface",
    companyId: "ycombinator",
    companyName: "Y Combinator",
    companyLogo: "/host_ycombinator.png",
    location: "San Francisco Bay Area",
    type: "Full-time",
    salary: "$250K - $500K",
    description:
      "This engineer builds Bookface, the software every YC company uses through the batch, along with forums, the alumni directory, the Demo Day investor portal and Launch YC. The stack is Rails, React and Postgres, and enjoying front-end work is close to a requirement. The role is in person in Dogpatch. Base pay comes with profit-sharing. Y Combinator hosts SF Ruby meetups.",
    chips: ["Fullstack", "Product Eng", "React", "PostgreSQL"],
    url: "https://jobs.ashbyhq.com/ycombinator/00c6950f-341f-4924-a456-ea32c9d5601d",
    postedDate: "2026-11-06",
  },
  "product-engineer-internal-tools-ycombinator": {
    id: "product-engineer-internal-tools-ycombinator",
    title: "Product Engineer, Internal Tools",
    companyId: "ycombinator",
    companyName: "Y Combinator",
    companyLogo: "/host_ycombinator.png",
    location: "San Francisco Bay Area",
    type: "Full-time",
    salary: "$250K - $500K",
    description:
      "This engineer builds software for YC's own partners, finance and legal teams, including Gmail plugins, company dashboards and the event and engagement tools that keep YC in touch with companies after the batch. The stack is Rails, React and Postgres. The role is in person in Dogpatch. Base pay comes with profit-sharing. Y Combinator hosts SF Ruby meetups.",
    chips: ["Fullstack", "Product Eng", "React", "PostgreSQL"],
    url: "https://jobs.ashbyhq.com/ycombinator/bbf8f36d-60bf-4168-b2b8-fac91bc4534c",
    postedDate: "2026-11-06",
  },
  "engineering-manager-frontend-wrapbook": {
    id: "engineering-manager-frontend-wrapbook",
    title: "Manager, Engineering - Frontend",
    companyName: "Wrapbook",
    location: "Remote (US)",
    type: "Full-time",
    salary: "$183K - $283.5K",
    description:
      "Wrapbook builds payroll, spend and accounting software for film and TV productions on a full-stack Rails app. This manager leads the Frontend Platform team, which owns the shared component system, data grids and reporting frameworks built with Hotwire and Stimulus. The posting asks for 4+ years of engineering management.",
    chips: ["Frontend", "Platform", "Hotwire", "PostgreSQL", "Mentorship"],
    url: "https://jobs.ashbyhq.com/wrapbook/20ae44c3-dc45-4289-a4c6-3c270191f52f",
    postedDate: "2026-11-06",
  },
  "staff-software-engineer-codepath": {
    id: "staff-software-engineer-codepath",
    title: "Staff Software Engineer",
    companyId: "codepath",
    companyName: "CodePath",
    location: "Remote (US)",
    type: "Full-time",
    salary: "$170K - $190K",
    description:
      "CodePath is a nonprofit that teaches computer science to college students, and its learning platform is a set of Ruby applications. This staff engineer builds new features in Rails, moves core components from Sinatra to Rails, brings AI into adaptive learning and helps decide what gets built. The posting asks for 10+ years of experience, at least 5 of them with Rails.",
    chips: ["Fullstack", "PostgreSQL", "Mentorship", "Public benefit"],
    url: "https://job-boards.greenhouse.io/codepath/jobs/5212924007",
    postedDate: "2026-11-01",
  },
  "software-engineering-manager-beyondfinance": {
    id: "software-engineering-manager-beyondfinance",
    title: "Software Engineering Manager",
    sponsorId: "beyondfinance",
    location: "Remote (US)",
    type: "Full-time",
    salary: "$170K - $210K",
    description:
      "Beyond Finance helps people get out of debt and has served over a million clients. This manager owns the technical direction and backend architecture for the pod that supports creditor negotiations, still reviews code and prototypes new patterns, and leads and mentors the team. Base pay comes with an annual bonus. The posting asks for Ruby on Rails, 5+ years building cloud applications, and care for data integrity across external integrations and sensitive financial data. Beyond Finance is a 2026 conference sponsor.",
    chips: ["Backend", "Mentorship", "High compliance"],
    url: "https://job-boards.greenhouse.io/beyondfinance/jobs/8256527",
    postedDate: "2026-10-05",
  },
  "senior-software-engineer-trust-checkr": {
    id: "senior-software-engineer-trust-checkr",
    title: "Senior Software Engineer, Trust",
    companyId: "checkr",
    companyName: "Checkr",
    companyLogo: "/host_checkr.png",
    location: "San Francisco, CA",
    type: "Full-time",
    salary: "$185K - $218K",
    description:
      "Checkr is hiring a senior full-stack engineer on its Trust team, the group that keeps the background-check platform honest at scale. The posting asks for advanced knowledge of Ruby (Rails) and JavaScript (React), 5+ years of full-stack experience, and comfort using AI tools day to day. Checkr has hosted the SF Ruby meetup.",
    chips: ["Fullstack", "React", "Security"],
    url: "https://job-boards.greenhouse.io/checkr/jobs/8163203",
    postedDate: "2026-09-06",
  },
  "senior-software-engineer-mvr-checkr": {
    id: "senior-software-engineer-mvr-checkr",
    title: "Senior Software Engineer (Ruby/Rails), MVR",
    companyId: "checkr",
    companyName: "Checkr",
    companyLogo: "/host_checkr.png",
    location: "San Francisco, CA (3+ days in office)",
    type: "Full-time",
    salary: "$185K - $218K",
    description:
      "Checkr is hiring a senior backend engineer for motor vehicle record screenings, from ordering and retrieving records to delivering them in reports. You own features from design to release, improve reliability and turnaround time, and mentor engineers. The posting asks for 5+ years on scalable backend systems. Checkr has hosted the SF Ruby meetup.",
    chips: ["Backend", "Mentorship", "High compliance"],
    url: "https://job-boards.greenhouse.io/checkr/jobs/8457905",
    postedDate: "2026-10-23",
  },
  "software-engineer-early-career-koah": {
    id: "software-engineer-early-career-koah",
    title: "Software Engineer, Early Career",
    startupId: "koah-labs",
    // Featured on purpose: junior Rails roles in the Bay Area are the hardest
    // listing for the board to find, and the one applicants ask for most.
    featured: true,
    location: "San Francisco, CA (In-person)",
    type: "Full-time",
    salary: "$120K - $160K + equity",
    description:
      "Koah Labs is hiring at the ground floor for an early-career engineer, one of the few genuinely junior Rails roles in the Bay Area right now. You help shape core systems in the ad network powering AI-native products, on a small team out of San Francisco with backgrounds at X, Apple, and Meta. Core application is Ruby on Rails, React, and TypeScript; data is PostgreSQL, ClickHouse, Redis, and Kafka; infra is Terraform and AWS.",
    chips: ["Fullstack", "React", "TypeScript", "Mentorship"],
    url: "https://jobs.ashbyhq.com/koahlabs/197c931d-3cda-44b3-b26b-470976730808",
    postedDate: "2026-09-06",
  },
  "software-engineer-backend-koah": {
    id: "software-engineer-backend-koah",
    title: "Software Engineer - Backend",
    startupId: "koah-labs",
    location: "San Francisco, CA (In-person)",
    type: "Full-time",
    salary: "$180K - $250K + equity",
    description:
      "Koah Labs is hiring a Backend Software Engineer to design data models, abstractions, and high-performance systems for the ad infrastructure powering AI-native products. Example projects: build scalable data models that align publisher and advertiser interests across multiple impressions per ad request, design abstractions for new ad formats and engagement tracking, build a low-latency frequency-capping system to prevent ad fatigue, and create schemas for high-volume ad bidding with exchanges. Stack: Ruby on Rails, React, TypeScript, PostgreSQL, ClickHouse, Redis, Kafka, AWS. Active users of palkan's layered design for Rails, Lefthook, Yabeda, and test-prof. Backed by Theory Ventures, Forerunner Ventures, and South Park Commons.",
    chips: ["Backend", "Data", "ClickHouse", "Kafka"],
    url: "https://jobs.ashbyhq.com/koahlabs/43616243-f485-480d-b31a-f89589a4b09d",
    postedDate: "2026-05-07",
  },
  "software-engineer-product-koah": {
    id: "software-engineer-product-koah",
    title: "Software Engineer - Product",
    startupId: "koah-labs",
    location: "San Francisco, CA (In-person)",
    type: "Full-time",
    salary: "$180K - $250K + equity",
    description:
      "Koah Labs is hiring a Product Software Engineer to ship across the stack and shape product direction for an ad network powering AI-native products. Lead initiatives end-to-end with high agency in product and technical design — optimize matching algorithms, build experiences reaching millions of users, partner with data and GTM teams, and run experiments to learn how users interact with AI-native products. Strong fit for former founders or early-stage engineers comfortable with ambiguity and fast feedback loops. Stack: Ruby on Rails, React, TypeScript, PostgreSQL, ClickHouse. Active users of palkan's layered design for Rails, Lefthook, Yabeda, and test-prof. Backed by Theory Ventures, Forerunner Ventures, and South Park Commons.",
    chips: ["Product Eng", "Fullstack", "React", "ClickHouse"],
    url: "https://jobs.ashbyhq.com/koahlabs/0e9b7d88-7698-45f6-890b-9e25cca0ee8b",
    postedDate: "2026-05-07",
  },
  "software-engineer-platform-koah": {
    id: "software-engineer-platform-koah",
    title: "Software Engineer - Platform",
    startupId: "koah-labs",
    location: "San Francisco, CA (In-person)",
    type: "Full-time",
    salary: "$180K - $250K + equity",
    description:
      "Koah Labs is hiring a Platform Software Engineer to design, build, and maintain the infrastructure powering an ad network for AI-native products. Operate serious systems at scale, own the platform layer beneath the product, and build reliable systems with rigor on performance and observability. Infra stack: Terraform, AWS, LGTM (Loki, Grafana, Tempo, Mimir), Tailscale, Cloudflare. Data: PostgreSQL, ClickHouse, Redis, Kafka, Python. Core app: Ruby on Rails, React, TypeScript. Active users of palkan's layered design for Rails, Lefthook, Yabeda, and test-prof. Backed by Theory Ventures, Forerunner Ventures, and South Park Commons.",
    chips: ["Platform", "Infra", "Terraform", "Kafka", "Polyglot"],
    url: "https://jobs.ashbyhq.com/koahlabs/729e2608-4a27-4aa7-895e-a427e55d466a",
    postedDate: "2026-05-07",
  },
  "founding-engineer-finta": {
    id: "founding-engineer-finta",
    title: "Founding Engineer (Ruby)",
    sponsorId: "finta",
    location: "San Francisco, CA",
    type: "Full-time",
    salary: "$150K - $250K + 5% equity",
    description:
      "Finta is hiring a Founding Engineer to collaborate directly with the CEO and designer on complete product features end-to-end, from backend to frontend. Work with Ruby on Rails, Hotwire, Stimulus, Tailwind, and Redis to build banking and accounting integrations with rigorous data-quality and reliability standards. Finta automates bookkeeping, files taxes, and gives companies real-time financial metrics. 6+ years of Rails experience required. Regular use of AI coding tools (Cursor, Claude Code) expected. $150-$250k base + 5% equity.",
    chips: ["Fullstack", "Hotwire", "Founding role", "AI-native"],
    url: "https://www.ycombinator.com/companies/finta/jobs/vg5fXEw-founding-engineer",
    postedDate: "2026-04-27",
  },
  "software-engineer-fullstack-thatch": {
    id: "software-engineer-fullstack-thatch",
    title: "Software Engineer: Full Stack",
    sponsorId: "thatch",
    location: "Remote (US) / San Francisco",
    type: "Full-time",
    salary: "$161K - $230K",
    description:
      "Thatch is hiring a Full Stack Software Engineer to own product areas spanning frontend and backend systems for its health benefits platform. Build across React, TailwindCSS, and Ruby on Rails to ship features that directly impact employer benefits management, employee onboarding, and payment systems. Strong product judgment, systems thinking, and a track record of shipping production applications required. $161k-$230k.",
    chips: ["Fullstack", "Payments", "React"],
    url: "https://thatch.com/jobs/software-engineer-full-stack-5113761008",
    postedDate: "2026-04-27",
  },
  "senior-staff-software-engineer-money-group-gusto": {
    id: "senior-staff-software-engineer-money-group-gusto",
    title: "Senior Staff Software Engineer, Money Group",
    sponsorId: "gusto",
    location: "San Francisco, Denver, or New York City",
    type: "Full-time",
    salary: "$189K - $236K ($223K+ in SF/NY)",
    description:
      "Gusto is hiring a Senior Staff Engineer to serve as a Technical Lead across the Money Group — its fastest-growing org and the cornerstone of Gusto's shift into a Small Business Finance Platform. Shape the technical vision for the systems powering financial accounts, money movement, lending, and expense controls, guiding architectural direction across 15-20 engineers while still prototyping and shipping. Help scale one of the largest Ruby/Rails and JavaScript/React applications in the world. $189k-$236k base in Denver and most remote locations, $223k+ in SF/NY + bonus + equity.",
    chips: ["Payments", "Backend", "Mentorship"],
    url: "https://job-boards.greenhouse.io/gusto/jobs/7654934",
    postedDate: "2026-07-07",
  },
  "staff-software-engineer-financial-platform-gusto": {
    id: "staff-software-engineer-financial-platform-gusto",
    title: "Staff Software Engineer, Financial Platform",
    sponsorId: "gusto",
    location: "San Francisco or Burlingame, CA (Hybrid) / Remote (US)",
    type: "Full-time",
    salary: "$163K - $247K",
    description:
      "Gusto's Financial Infrastructure team owns the money and asset flows behind Gusto Retirement: payments, settlements, reconciliation, 401(k) loans, KYB/KYC, and tax and compliance integrations. This hands-on staff role owns backend services and APIs end to end and mentors engineers. Eight-plus years, with Ruby on Rails or a comparable backend framework. $163K to $204K in Denver and most remote locations, $197K to $247K in SF, Seattle, and New York, plus equity.",
    chips: ["Payments", "Backend", "Mentorship"],
    url: "https://job-boards.greenhouse.io/gusto/jobs/8205075",
    postedDate: "2026-10-02",
  },
  "staff-software-engineer-core-platforms-gusto": {
    id: "staff-software-engineer-core-platforms-gusto",
    title: "Staff Software Engineer, Core AI Platforms",
    sponsorId: "gusto",
    location: "San Francisco, Denver, or New York City (Hybrid)",
    type: "Full-time",
    salary: "$197K - $247K",
    description:
      "Gusto is hiring a Staff Software Engineer to join the Core AI Platforms team — engineering the core business engine that 5+ product teams depend on. Help scale one of the largest Ruby/Rails + JavaScript/React applications in the world. Build reliable backend services, set the engineering standard for those around you, and partner with Product Engineering, Product Management, Data, and Design to translate customer pain points into solutions. AI is a fundamental part of how work gets done at Gusto. Hybrid in SF / Denver / NYC. $163k-$204k base depending on location + bonus + equity.",
    chips: ["Platform", "Backend", "AI-native"],
    url: "https://job-boards.greenhouse.io/gusto/jobs/7760341",
    postedDate: "2026-05-15",
  },
  "staff-software-engineer-onboarding-platform-gusto": {
    id: "staff-software-engineer-onboarding-platform-gusto",
    title: "Staff Software Engineer, Onboarding Platform",
    sponsorId: "gusto",
    location: "San Francisco, CA (Hybrid)",
    type: "Full-time",
    salary: "$197K - $247K",
    description:
      "The Onboarding Platform team builds the models, orchestration and reusable components behind new ways to start on Gusto, on the web and inside LLM assistants. This staff role works full stack, sets technical direction and drives adoption across product teams. The stack is Ruby on Rails with React and TypeScript.",
    chips: ["Fullstack", "Platform", "TypeScript", "Mentorship"],
    url: "https://job-boards.greenhouse.io/gusto/jobs/8244949",
    postedDate: "2026-11-19",
  },
  "senior-staff-engineer-expansion-experiences-gusto": {
    id: "senior-staff-engineer-expansion-experiences-gusto",
    title: "Senior Staff Engineer, Expansion Experiences",
    sponsorId: "gusto",
    location: "San Francisco, CA (Hybrid)",
    type: "Full-time",
    salary: "$225K - $275K in SF and NYC, $191K - $240K elsewhere",
    description:
      "Gusto's Expansion Experiences team owns the path from a customer's need to the product they adopt. This senior staff role shapes the technical approach for recommendations and conversion, runs experiments and mentors engineers. Ruby on Rails, React, GraphQL and TypeScript are the stack.",
    chips: ["Fullstack", "Product Eng", "GraphQL", "Mentorship"],
    url: "https://job-boards.greenhouse.io/gusto/jobs/8244981",
    postedDate: "2026-10-24",
  },
  "staff-software-engineer-expansion-experiences-gusto": {
    id: "staff-software-engineer-expansion-experiences-gusto",
    title: "Staff Software Engineer, Expansion Experiences",
    sponsorId: "gusto",
    location: "San Francisco, CA (Hybrid)",
    type: "Full-time",
    salary: "$199K - $247K",
    description:
      "On Expansion Experiences you build recommendations, nurture campaigns, booking flows and plan upgrade features for Gusto customers. You design the backend APIs and data models behind them and test changes with A/B experiments. The stack is Ruby on Rails, React, GraphQL and TypeScript.",
    chips: ["Fullstack", "Product Eng", "GraphQL", "Mentorship"],
    url: "https://job-boards.greenhouse.io/gusto/jobs/8244957",
    postedDate: "2026-10-24",
  },
  "staff-software-engineer-compliance-intelligence-gusto": {
    id: "staff-software-engineer-compliance-intelligence-gusto",
    title: "Staff Software Engineer, Compliance Intelligence",
    sponsorId: "gusto",
    location: "San Francisco, CA (Hybrid)",
    type: "Full-time",
    salary: "$212K - $269K",
    description:
      "The Compliance Intelligence team builds the knowledge base and engine that tell each Gusto customer which obligations apply. You own the validation pipelines and LLM evals behind it and work with Legal and Compliance. The posting asks for Rails or a comparable backend framework.",
    chips: ["Backend", "AI/ML", "Data", "Mentorship"],
    url: "https://job-boards.greenhouse.io/gusto/jobs/8311020",
    postedDate: "2026-12-03",
  },
  "senior-staff-software-engineer-agent-partner-experiences-gusto": {
    id: "senior-staff-software-engineer-agent-partner-experiences-gusto",
    title: "Senior Staff Software Engineer, Gusto Agent & Partner Experiences (API)",
    sponsorId: "gusto",
    location: "San Francisco, Denver, or New York City (Hybrid)",
    type: "Full-time",
    salary: "$251K - $278K in SF and NYC, $213K - $236K elsewhere",
    description:
      "This role designs the API contracts and agent-facing tools that AI models and partners use to reach Gusto. You work directly in its Ruby on Rails codebase, set reliability practices and mentor engineers. The posting asks for a Ruby and Rails expert.",
    chips: ["Backend", "Platform", "GraphQL", "AI-native"],
    url: "https://job-boards.greenhouse.io/gusto/jobs/8168216",
    postedDate: "2026-10-24",
  },
  "software-engineer-financial-data-payments-gusto": {
    id: "software-engineer-financial-data-payments-gusto",
    title: "Software Engineer, Financial Data & Payments",
    sponsorId: "gusto",
    location: "San Francisco or New York City (Hybrid)",
    type: "Full-time",
    salary: "Not disclosed",
    description:
      "You build the ledger, subledger and reconciliation systems that record every payment at Gusto, and own the payment profile behind employer and employee payouts. The team works in one of the largest Rails and React applications in the world. Rails experience is a bonus.",
    chips: ["Payments", "Backend", "High compliance"],
    url: "https://job-boards.greenhouse.io/gusto/jobs/8360497",
    postedDate: "2026-10-24",
  },
  "staff-software-engineer-core-products-gusto": {
    id: "staff-software-engineer-core-products-gusto",
    title: "Staff Software Engineer, Core Products",
    sponsorId: "gusto",
    location: "San Francisco or New York City (Hybrid)",
    type: "Full-time",
    salary: "$197K - $247K",
    description:
      "Core Products covers Payroll, Benefits, HR, Retirement, Gusto Money, Solo and Pro. This staff role owns features from spec to launch and mentors engineers on large-scale problems. The work scales one of the largest Ruby on Rails and React applications in the world.",
    chips: ["Fullstack", "Product Eng", "Mentorship"],
    url: "https://job-boards.greenhouse.io/gusto/jobs/8008696",
    postedDate: "2026-10-24",
  },
  "staff-software-engineer-gustie-assist-gusto": {
    id: "staff-software-engineer-gustie-assist-gusto",
    title: "Staff Software Engineer, Gustie Assist",
    sponsorId: "gusto",
    location: "San Francisco, Denver, or New York City (Hybrid)",
    type: "Full-time",
    salary: "Not disclosed",
    description:
      "Gustie Assist is the AI agent platform behind Gusto support. You build the agent runtime, tool layer, backend and frontend, with human approval and an auditable permissions model, plus evaluation and monitoring. The backend is Rails and GraphQL.",
    chips: ["Fullstack", "AI/ML", "GraphQL", "AI-native"],
    url: "https://job-boards.greenhouse.io/gusto/jobs/8417564",
    postedDate: "2026-12-09",
  },
  "staff-software-engineer-payroll-platform-gusto": {
    id: "staff-software-engineer-payroll-platform-gusto",
    title: "Staff Software Engineer, Payroll Platform",
    sponsorId: "gusto",
    location: "San Francisco, CA (Hybrid)",
    type: "Full-time",
    salary: "$197K - $247K",
    description:
      "You build the backend services and internal APIs that Gusto's product teams and Embedded Payroll partners use to run payroll. This is a fully backend role in a regulated domain, and Ruby experience is strongly preferred. The posting asks for 8+ years, and onboarding includes travel to Denver.",
    chips: ["Backend", "Platform", "High compliance", "AI-native"],
    url: "https://job-boards.greenhouse.io/gusto/jobs/7441084",
    postedDate: "2026-11-01",
  },
  "staff-software-engineer-invoicing-billing-gusto": {
    id: "staff-software-engineer-invoicing-billing-gusto",
    title: "Staff Software Engineer, Invoicing and Billing",
    sponsorId: "gusto",
    location: "San Francisco, CA (Hybrid)",
    type: "Full-time",
    salary: "$197K - $247K",
    description:
      "You build the billing platform behind Gusto: usage jobs, subscriptions, invoices, payments and accounting integrations, including multi-entity and multi-currency billing. The work scales one of the largest Ruby on Rails and React applications in the world. Rails experience or interest is expected.",
    chips: ["Payments", "Backend", "Mentorship"],
    url: "https://job-boards.greenhouse.io/gusto/jobs/8204403",
    postedDate: "2026-10-24",
  },
  "staff-software-engineer-peo-gusto": {
    id: "staff-software-engineer-peo-gusto",
    title: "Staff Software Engineer, PEO",
    sponsorId: "gusto",
    location: "San Francisco, CA (Hybrid)",
    type: "Full-time",
    salary: "$197K - $247K",
    description:
      "The PEO Growth pod owns the path for businesses adopting Gusto's PEO. This staff role owns onboarding, sets technical direction in a regulated domain and runs experiments on the funnel. The stack is Ruby on Rails with React and TypeScript.",
    chips: ["Fullstack", "Product Eng", "TypeScript", "High compliance"],
    url: "https://job-boards.greenhouse.io/gusto/jobs/8244969",
    postedDate: "2026-10-25",
  },
  "staff-software-engineer-retirement-ai-gusto": {
    id: "staff-software-engineer-retirement-ai-gusto",
    title: "Staff Software Engineer, Retirement AI",
    sponsorId: "gusto",
    location: "San Francisco, Denver, or New York City",
    type: "Full-time",
    salary: "$227K - $284K in SF and NYC, $187K - $234K in Denver",
    description:
      "A small senior team builds production LLM features for Gusto Retirement: RAG flows, agents and tool loops. They sit on services and APIs with a Rails backend and a React frontend. The posting asks for Rails or a comparable language.",
    chips: ["AI/ML", "Fullstack", "AI-native", "Product Eng"],
    url: "https://job-boards.greenhouse.io/gusto/jobs/7986047",
    postedDate: "2026-10-25",
  },
  "staff-software-engineer-retirement-money-planning-gusto": {
    id: "staff-software-engineer-retirement-money-planning-gusto",
    title: "Staff Software Engineer, Retirement Money Planning",
    sponsorId: "gusto",
    location: "San Francisco, Burlingame, Denver, or New York City (Hybrid)",
    type: "Full-time",
    salary: "$197K - $247K in SF and NYC, $163K - $204K in Denver",
    description:
      "You own backend services and the interfaces savers use to manage 401(k)s, IRAs and related accounts. Rails experience is a must, alongside Sidekiq or Kafka, React and GraphQL. The team works closely with Product, Design and Compliance.",
    chips: ["Fullstack", "Payments", "Sidekiq", "GraphQL", "High compliance"],
    url: "https://job-boards.greenhouse.io/gusto/jobs/8205624",
    postedDate: "2026-10-25",
  },
  "staff-software-engineer-retirement-engineering-gusto": {
    id: "staff-software-engineer-retirement-engineering-gusto",
    title: "Staff Software Engineer, Retirement Engineering",
    sponsorId: "gusto",
    location: "San Francisco, Denver, or New York City (Hybrid)",
    type: "Full-time",
    salary: "$197K - $247K in SF and NYC, $163K - $204K in Denver",
    description:
      "The Core 401(k) team builds the services and APIs that let tens of thousands of businesses offer retirement plans. You own full stack systems end to end and work with product, compliance and operations. The posting asks for 8+ years, message-based systems like Sidekiq, GraphQL, React, and Rails or a comparable framework.",
    chips: ["Fullstack", "Payments", "Sidekiq", "GraphQL", "High compliance"],
    url: "https://job-boards.greenhouse.io/gusto/jobs/8247588",
    postedDate: "2026-11-23",
  },
  "staff-software-engineer-solo-gusto": {
    id: "staff-software-engineer-solo-gusto",
    title: "Staff Software Engineer, Solo",
    sponsorId: "gusto",
    location: "San Francisco, CA (Hybrid)",
    type: "Full-time",
    salary: "$197K - $247K",
    description:
      "Solo is Gusto's product for one-person businesses. A small team under one engineering manager builds it with data science, design and go-to-market partners. The stack is Ruby on Rails, React, TypeScript and GraphQL, with MCP tools in the product.",
    chips: ["Fullstack", "Product Eng", "GraphQL", "TypeScript", "AI-native"],
    url: "https://job-boards.greenhouse.io/gusto/jobs/8208422",
    postedDate: "2026-10-25",
  },
  "staff-software-engineer-tax-accounts-gusto": {
    id: "staff-software-engineer-tax-accounts-gusto",
    title: "Staff Software Engineer, Tax Accounts",
    sponsorId: "gusto",
    location: "San Francisco, Denver, or New York City (Hybrid)",
    type: "Full-time",
    salary: "$197K - $247K in SF and NYC, $163K - $204K in Denver",
    description:
      "The Tax Accounts team keeps employer and employee tax account data in sync with hundreds of tax agencies. The work spans frontend, backend APIs, data models and automation, in Gusto's Rails codebase. Rails experience or interest is expected.",
    chips: ["Fullstack", "Backend", "High compliance", "Mentorship"],
    url: "https://job-boards.greenhouse.io/gusto/jobs/8039516",
    postedDate: "2026-10-25",
  },
  "staff-software-engineer-tax-experiences-gusto": {
    id: "staff-software-engineer-tax-experiences-gusto",
    title: "Staff Software Engineer, Tax Experiences",
    sponsorId: "gusto",
    location: "San Francisco, CA (Hybrid)",
    type: "Full-time",
    salary: "$197K - $247K",
    description:
      "The Tax Experiences team owns what customers see around taxes, from onboarding through payments and filings. You work across the full stack with React and TypeScript on the front and Ruby on Rails, SQL or another backend language behind it.",
    chips: ["Fullstack", "Product Eng", "TypeScript", "High compliance"],
    url: "https://job-boards.greenhouse.io/gusto/jobs/7918214",
    postedDate: "2026-10-25",
  },
  "staff-product-software-engineer-consumer-money-gusto": {
    id: "staff-product-software-engineer-consumer-money-gusto",
    title: "Staff Product Software Engineer, Consumer Money",
    sponsorId: "gusto",
    location: "San Francisco, CA (Hybrid)",
    type: "Full-time",
    salary: "$197K - $247K",
    description:
      "The Consumer Money team builds on-demand pay, high-yield cash accounts and automated savings anchored to the paycheck. This staff role builds and scales those products and incubates new financial platform pieces. The posting lists Ruby on Rails, GraphQL, React and TypeScript as the stack and asks for 8+ years.",
    chips: ["Fullstack", "Product Eng", "Payments", "GraphQL", "High compliance"],
    url: "https://job-boards.greenhouse.io/gusto/jobs/8168064",
    postedDate: "2026-11-17",
  },
  "software-engineer-intern-summer-2027-gusto": {
    id: "software-engineer-intern-summer-2027-gusto",
    title: "Software Engineer Internship (Summer 2027)",
    sponsorId: "gusto",
    location: "San Francisco, CA (Hybrid)",
    type: "Internship",
    salary: "$58.65/hr undergraduate, $64.42/hr graduate",
    description:
      "A 12-week hybrid summer internship embedded in a Gusto engineering team, with a mentor and a manager. Interns write, test and ship code on the roadmap and join technical design. The posting lists Ruby on Rails, TypeScript, React and GraphQL among the stack, and asks for students graduating between May and December 2028.",
    chips: ["Fullstack", "Mentorship", "GraphQL", "React"],
    entryLevel: true,
    url: "https://job-boards.greenhouse.io/gusto/jobs/8415853",
    postedDate: "2026-12-02",
  },
  "principal-web-developer-superconductor": {
    id: "principal-web-developer-superconductor",
    title: "Principal Web Developer (Rails)",
    sponsorId: "superconductor",
    location: "East Bay, CA (Hybrid)",
    type: "Full-time",
    description:
      "Superconductor is building a platform where AI agents find work autonomously across customer emails, bug reports, session replays, Slack threads, and X posts, then ship code while you sleep. The Principal Web Developer is the architect, reviewer, and quality guardian for the fleet: defining patterns, evolving the Rails application architecture, writing agent instructions and coding standards, and being the last line of defense before code reaches production. A realistic goal from the team: ship more quality code in your first month than you did in all of 2025. Team of 7, $7M raised, founders previously co-founded Gradescope and were AI PhDs at UC Berkeley. Hybrid in the East Bay (3 days in a BART-accessible office, 2 from home). 10+ years of Rails experience required, ideally 15+. Bonus points for active Rails community involvement (conferences, gems, open source) and experience with React, Tailwind, Stimulus, Turbo, Hotwire, and AI coding tools like Claude Code, Cursor, or Copilot.",
    chips: ["Backend", "Hotwire", "AI-native", "Mentorship"],
    url: "https://jobs.ashbyhq.com/superconductor/806417c7-52c3-4820-b059-74b35ef2cf2f",
    postedDate: "2026-05-18",
  },
  "software-engineer-ubicloud": {
    id: "software-engineer-ubicloud",
    title: "Software Engineer",
    sponsorId: "ubicloud",
    location: "San Francisco, CA / Remote",
    type: "Full-time",
    salary: "$95K - $250K + 0.15%-0.50% equity",
    description:
      "Ubicloud is building an open-source alternative to the big clouds — elastic compute, block storage, managed PostgreSQL, GitHub Actions runners, Kubernetes, and AI inference — serving 500+ customers. The control plane is written in Ruby on the Roda framework with Sequel and PostgreSQL (not Rails), and that codebase is fully open source. You'll work across the Postgres, GitHub Actions, and AI inference products, building real systems software in Ruby. Mid-stage role (2-8 years). $95K-$250K base + 0.15%-0.50% equity.",
    chips: ["Backend", "Roda", "PostgreSQL", "Open source"],
    url: "https://www.ycombinator.com/companies/ubicloud/jobs/j4bntEJ-software-engineer",
    postedDate: "2026-06-19",
  },
  "senior-software-engineer-accounting-angellist": {
    id: "senior-software-engineer-accounting-angellist",
    title: "Senior Software Engineer, Accounting",
    sponsorId: "angellist",
    location: "San Francisco, CA / New York, NY (Hybrid)",
    type: "Full-time",
    salary: "$200K+ base + equity",
    description:
      "AngelList is hiring a back-end-focused Senior Software Engineer on its Accounting team to build the accounting infrastructure behind its fund-management platform — scalable systems that model financial workflows, read and write to the general ledger, and produce audit-ready outputs with rigorous data integrity. Stack is Ruby on Rails (or a similar MVC framework), React, TypeScript, Postgres, and MySQL. 5+ years of experience, back-end weighted, with room to venture into the React/TypeScript frontend. Hybrid, two days per week in SF or NYC.",
    chips: ["Backend", "Data", "PostgreSQL"],
    url: "https://www.angellist.com/careers/9870a63b-ac75-436b-b1a6-a2fb006afd1c",
    postedDate: "2026-06-19",
  },
  "senior-software-engineer-payments-angellist": {
    id: "senior-software-engineer-payments-angellist",
    title: "Senior Software Engineer, Payments",
    sponsorId: "angellist",
    location: "San Francisco, CA / New York, NY (Hybrid)",
    type: "Full-time",
    salary: "$200K+ base + equity",
    description:
      "AngelList's Nova is the banking and payments network for private markets: $1.2B+ in deposits and $100M+ a week moving between funds and investors. This engineer owns core systems end to end, including the ledger, ACH and wire integrations, KYC and PII handling, and their on-call. The posting asks for 5+ years of backend work, payments or ledger experience, and comfort in a Ruby on Rails codebase. Hybrid, two days a week in SF or NYC.",
    chips: ["Backend", "Payments", "High compliance"],
    url: "https://www.angellist.com/careers/715b6b72-3ea8-40c5-afc0-3870a301b224",
    postedDate: "2026-11-01",
  },
  "software-engineer-growth-chime": {
    id: "software-engineer-growth-chime",
    title: "Software Engineer, Growth",
    sponsorId: "chime",
    location: "San Francisco, CA",
    type: "Full-time",
    salary: "$133K - $184K",
    description:
      "Chime is hiring a full-stack Growth Engineer to build product experiences that move business metrics: React and TypeScript on the front end, Rails and Go services behind it. You work closely with product, design, and data science on features that drive member growth. Chime is an Emerald sponsor of the SF Ruby Conference.",
    chips: ["Fullstack", "React", "TypeScript", "Go"],
    url: "https://job-boards.greenhouse.io/chime/jobs/8782503002",
    postedDate: "2026-09-04",
  },
  "software-engineer-membership-chime": {
    id: "software-engineer-membership-chime",
    title: "Software Engineer, Membership",
    sponsorId: "chime",
    location: "San Francisco, CA",
    type: "Full-time",
    salary: "$133K - $184K",
    description:
      "Chime is hiring a full-stack engineer for its Membership team, building and evolving the features that deepen member engagement and retention across Chime's membership products. The posting asks for proven experience with Ruby on Rails or a comparable framework, alongside TypeScript and React.",
    chips: ["Fullstack", "React", "TypeScript"],
    url: "https://job-boards.greenhouse.io/chime/jobs/8614188002",
    postedDate: "2026-09-04",
  },
  "software-engineer-lending-chime": {
    id: "software-engineer-lending-chime",
    title: "Software Engineer, Lending",
    sponsorId: "chime",
    location: "San Francisco, CA",
    type: "Full-time",
    salary: "$133K - $184K + bonus, equity",
    description:
      "Chime is hiring a Software Engineer in the Lending org, building the backend platforms behind its credit and liquidity products (MyPay earned-wage access, SpotMe overdraft, and Instant Loans). You'll design real-time money movement, underwriting, ledgering, and repayment systems where correctness, reliability, and auditability matter, working in Ruby on Rails alongside Product, Risk, and Finance. Chime is the largest US consumer fintech, helping everyday Americans build credit and get ahead.",
    chips: ["Backend", "Payments", "High compliance"],
    url: "https://careers.chime.com/jobs/8657011002/software-engineer-lending/",
    postedDate: "2026-08-02",
  },
  "software-engineer-trust-safety-chime": {
    id: "software-engineer-trust-safety-chime",
    title: "Software Engineer, Trust & Safety",
    sponsorId: "chime",
    location: "San Francisco, CA (Hybrid; also Chicago)",
    type: "Full-time",
    salary: "$117K - $184K",
    description:
      "Chime's Trust & Safety team is modernizing one of the platforms that keeps members safe from fraud and risk. This backend engineer sets technical direction on projects, designs the APIs behind the mobile app, and mentors other engineers. The posting asks for Ruby on Rails or a comparable framework, plus transactional databases and caching.",
    chips: ["Backend", "Security", "Mentorship"],
    url: "https://job-boards.greenhouse.io/chime/jobs/8875663002",
    postedDate: "2026-10-19",
  },
  "tech-lead-manager-growth-chime": {
    id: "tech-lead-manager-growth-chime",
    title: "Tech Lead Manager, Growth",
    sponsorId: "chime",
    location: "San Francisco, CA (On-site)",
    type: "Full-time",
    salary: "$199K - $275K",
    description:
      "Chime's Growth squad runs fast experiments on referrals, enrollment and direct deposit. You manage three to five engineers, own the squad's growth metric and still ship production code. The stack is React, TypeScript, Ruby on Rails and Go, and the posting asks for two years of managing engineers.",
    chips: ["Fullstack", "Product Eng", "Payments", "React", "Go"],
    url: "https://boards.greenhouse.io/chime/jobs/8788316002?gh_jid=8788316002",
    postedDate: "2026-12-02",
  },
  "tech-lead-manager-cards-chime": {
    id: "tech-lead-manager-cards-chime",
    title: "Tech Lead Manager, Cards",
    sponsorId: "chime",
    location: "San Francisco, CA (On-site)",
    type: "Full-time",
    salary: "$199K - $275K",
    description:
      "Chime's Cards org is hiring a tech lead manager for one of its squads. You manage four or five engineers, own the squad's delivery and still ship production code. The posting names Ruby, React Native and distributed systems. Chime is an Emerald sponsor of the SF Ruby Conference.",
    chips: ["Backend", "Payments", "Mentorship"],
    url: "https://boards.greenhouse.io/chime/jobs/8609159002",
    postedDate: "2026-11-01",
  },
  "senior-software-engineer-growth-chime": {
    id: "senior-software-engineer-growth-chime",
    title: "Senior Software Engineer, Growth",
    sponsorId: "chime",
    location: "San Francisco, CA (On-site)",
    type: "Full-time",
    salary: "$164K - $227K",
    description:
      "Chime's Growth team is hiring a senior full-stack engineer to own consumer features end to end, from member-facing interfaces to Rails services and APIs, and the A/B experiments that measure their impact. The front end is React and TypeScript, with APIs behind a React Native app. Chime is an Emerald sponsor of the SF Ruby Conference.",
    chips: ["Fullstack", "React", "TypeScript", "React Native"],
    url: "https://boards.greenhouse.io/chime/jobs/8627466002",
    postedDate: "2026-10-23",
  },
  "senior-software-engineer-lending-chime": {
    id: "senior-software-engineer-lending-chime",
    title: "Senior Software Engineer, Lending",
    sponsorId: "chime",
    location: "San Francisco, CA or New York, NY (Hybrid)",
    type: "Full-time",
    salary: "$164K - $259K",
    description:
      "Chime's Lending org builds credit, liquidity, and money-movement products and the backend platforms behind them. This senior engineer leads cross-team backend architecture and delivery with Product, Risk, and Finance, and shapes engineering practices. The posting prefers Ruby on Rails or a comparable framework. Chime is an Emerald sponsor of the SF Ruby Conference.",
    chips: ["Backend", "Payments", "High compliance", "Mentorship"],
    url: "https://boards.greenhouse.io/chime/jobs/8656937002",
    postedDate: "2026-10-23",
  },
  "senior-software-engineer-trust-safety-chime": {
    id: "senior-software-engineer-trust-safety-chime",
    title: "Senior Software Engineer, Trust & Safety",
    sponsorId: "chime",
    location: "San Francisco, CA or Chicago, IL (Hybrid)",
    type: "Full-time",
    salary: "$164K - $259K",
    description:
      "Chime's Trust & Safety team is modernizing its risk platform, and this senior engineer sets technical direction, builds low-latency APIs and backend services, and mentors others. The posting requires Ruby on Rails or a comparable framework and includes an on-call rotation. Chime is an Emerald sponsor of the SF Ruby Conference.",
    chips: ["Backend", "Security", "Mentorship"],
    url: "https://boards.greenhouse.io/chime/jobs/8875820002",
    postedDate: "2026-10-23",
  },
  "software-engineer-infrastructure-chime": {
    id: "software-engineer-infrastructure-chime",
    title: "Software Engineer, Infrastructure",
    sponsorId: "chime",
    location: "San Francisco, CA, New York, NY or Chicago, IL",
    type: "Full-time",
    salary: "$133K - $184K",
    description:
      "Chime's Infrastructure team runs the AWS, networking, Kubernetes, Terraform and observability systems the company runs on, and builds the self-service tools the rest of engineering uses. Those tools are written in Ruby on Rails and Go, and the posting asks for strong experience in both. Chime is an Emerald sponsor of the SF Ruby Conference.",
    chips: ["Infra", "Platform", "Go", "Terraform", "Polyglot"],
    url: "https://boards.greenhouse.io/chime/jobs/8616359002",
    postedDate: "2026-10-24",
  },
  "software-engineer-infrastructure-platform-chime": {
    id: "software-engineer-infrastructure-platform-chime",
    title: "Software Engineer, Infrastructure Platform",
    sponsorId: "chime",
    location: "San Francisco, CA, New York, NY or Chicago, IL",
    type: "Full-time",
    salary: "$133K - $184K",
    description:
      "Chime's Infrastructure Platform team owns how engineers work with Terraform, ArgoCD, AWS and the Kubernetes Helm charts behind continuous deployment. You build the self-service tooling, written in Ruby on Rails and Go, and the posting asks for strong experience in both. Chime is an Emerald sponsor of the SF Ruby Conference.",
    chips: ["Platform", "DevOps", "Go", "Terraform", "Polyglot"],
    url: "https://boards.greenhouse.io/chime/jobs/8859182002",
    postedDate: "2026-10-24",
  },
  "tech-lead-manager-human-agent-tooling-chime": {
    id: "tech-lead-manager-human-agent-tooling-chime",
    title: "Tech Lead Manager, Human Agent Tooling",
    sponsorId: "chime",
    location: "San Francisco, CA (On-site)",
    type: "Full-time",
    salary: "$199K - $275K",
    description:
      "Chime is hiring a tech lead manager for Human Agent Tooling in Trust & Safety: the agent workspace, case management and member context its support agents work in. You lead a squad of 3 to 5 engineers and still ship production code, and the posting asks for proven experience with Ruby on Rails or a comparable framework. Chime is an Emerald sponsor of the SF Ruby Conference.",
    chips: ["Fullstack", "Product Eng", "Mentorship"],
    url: "https://boards.greenhouse.io/chime/jobs/8525743002",
    postedDate: "2026-10-24",
  },
  "senior-software-engineer-membership-experience-chime": {
    id: "senior-software-engineer-membership-experience-chime",
    title: "Senior Software Engineer, Membership Experience",
    sponsorId: "chime",
    location: "San Francisco, CA (On-site)",
    type: "Full-time",
    salary: "$164K - $227K",
    description:
      "Chime's Membership team builds the features that deepen member engagement and retention. This senior engineer owns projects end to end, from APIs to the front-end surfaces in Chime's mobile app, and mentors others. The posting asks for proven experience with Ruby on Rails or a comparable framework. Chime is an Emerald sponsor of the SF Ruby Conference.",
    chips: ["Fullstack", "Product Eng", "React", "TypeScript"],
    url: "https://boards.greenhouse.io/chime/jobs/8900232002?gh_jid=8900232002",
    postedDate: "2026-10-31",
  },
  "software-engineer-membership-experience-chime": {
    id: "software-engineer-membership-experience-chime",
    title: "Software Engineer, Membership Experience",
    sponsorId: "chime",
    location: "San Francisco, CA (On-site)",
    type: "Full-time",
    salary: "$133K - $184K",
    description:
      "Chime's Membership team builds the features that deepen member engagement and retention. This engineer works across the stack, from APIs to the front-end surfaces in Chime's mobile app, and ships experiments with product, design, and data science. The posting asks for 2+ years and Ruby on Rails or a comparable framework. Chime is an Emerald sponsor of the SF Ruby Conference.",
    chips: ["Fullstack", "Product Eng", "React", "TypeScript"],
    url: "https://boards.greenhouse.io/chime/jobs/8922481002?gh_jid=8922481002",
    postedDate: "2026-10-31",
  },
  "software-engineer-deposits-insights-chime": {
    id: "software-engineer-deposits-insights-chime",
    title: "Software Engineer, Deposits & Insights",
    sponsorId: "chime",
    location: "San Francisco, CA (On-site)",
    type: "Full-time",
    salary: "$156K - $184K",
    description:
      "Chime's Deposits & Insights team builds Spending Insights, Planner, Sweepstakes and in-app tax filing from members' transaction data. This backend engineer ships APIs and services end to end and runs experiments behind feature flags. The posting asks for 3+ years and Ruby on Rails or a comparable framework. Chime is an Emerald sponsor of the SF Ruby Conference.",
    chips: ["Backend", "Product Eng", "GraphQL"],
    url: "https://boards.greenhouse.io/chime/jobs/8944925002?gh_jid=8944925002",
    postedDate: "2026-12-05",
  },
  "software-engineer-i-promotions-handshake": {
    id: "software-engineer-i-promotions-handshake",
    title: "Software Engineer I, Promotions",
    companyName: "Handshake",
    location: "San Francisco, CA (On-site)",
    type: "Full-time",
    salary: "$140K - $170K",
    entryLevel: true,
    description:
      "Handshake's Promotions team builds promoted content across job search, the feed, digest, and inbox: auctions, content delivery, event tracking, and applicant attribution. This full-stack role asks for 1 to 3 years and proficiency in Ruby on Rails, Go, or Python. Five days a week in the San Francisco office.",
    chips: ["Fullstack", "Backend", "Data", "Polyglot"],
    url: "https://jobs.ashbyhq.com/Handshake/c2cea12b-4dba-4782-ac2d-279c6865a4b7",
    postedDate: "2026-10-31",
  },
  "software-engineer-intern-handshake": {
    id: "software-engineer-intern-handshake",
    title: "Software Engineer Intern",
    companyName: "Handshake",
    location: "San Francisco, CA (On-site)",
    type: "Internship",
    salary: "$49/hour",
    description:
      "A paid summer 2027 internship of 10 to 12 weeks on the team behind student discovery, jobs and job search. Interns ship features end to end across React and TypeScript on the front and Ruby on Rails, Go or Python on the back. Five days a week in the San Francisco office.",
    chips: ["Fullstack", "React", "TypeScript", "Polyglot", "Mentorship"],
    url: "https://jobs.ashbyhq.com/handshake/6741d7db-47e5-4ccf-835c-0abb2d03d774",
    postedDate: "2026-12-17",
  },
  "senior-staff-engineer-tax-platform-gusto": {
    id: "senior-staff-engineer-tax-platform-gusto",
    title: "Senior Staff Engineer, Tax Platform Engineering",
    sponsorId: "gusto",
    location: "San Francisco, CA (also Denver, New York, Chicago)",
    type: "Full-time",
    salary: "$223K - $278K",
    description:
      "Gusto is hiring a Senior Staff Engineer on Tax Platform Engineering to build the core platform behind tax compliance for millions of people, guiding projects end to end from feature spec to rollout. The posting describes the work as helping scale one of the largest Ruby/Rails and TypeScript/React applications in the world. Gusto powers payroll, benefits, and HR for more than 500,000 small businesses.",
    chips: ["Platform", "Backend", "TypeScript"],
    url: "https://job-boards.greenhouse.io/gusto/jobs/8013480",
    postedDate: "2026-09-04",
  },
  "software-engineer-infrastructure-thatch": {
    id: "software-engineer-infrastructure-thatch",
    title: "Software Engineer: Infrastructure",
    sponsorId: "thatch",
    location: "Remote (US) / San Francisco, CA",
    type: "Full-time",
    salary: "$180K - $250K",
    description:
      "Thatch is hiring an Infrastructure Engineer to ensure reliability, security, and performance across its HIPAA-compliant environment, building infrastructure-as-code and improving CI/CD. Stack is Ruby on Rails, PostgreSQL, and Terraform. Thatch is building the modern ICHRA health-benefits platform that lets employers give employees money to buy their own health coverage.",
    chips: ["Infra", "DevOps", "Terraform", "High compliance"],
    url: "https://thatch.com/jobs/software-engineer-infrastructure-5161129008",
    postedDate: "2026-06-19",
  },
  "software-engineer-backend-thatch": {
    id: "software-engineer-backend-thatch",
    title: "Software Engineer: Backend",
    sponsorId: "thatch",
    location: "Remote (US) / San Francisco, CA",
    type: "Full-time",
    salary: "$161K - $230K",
    description:
      "Thatch gives employees a healthcare budget in place of a one-size-fits-all plan. This engineer designs the Rails backend behind enrollments, payments and payroll: the data models and fund flows that move real money, and the integrations with payroll providers, banks and insurance carriers. The posting asks for production backend experience and some mentoring or technical direction. Prior Ruby helps but is not required. Hiring across levels.",
    chips: ["Backend", "Payments", "High compliance"],
    url: "https://thatch.com/jobs/software-engineer-backend-5113759008",
    postedDate: "2026-10-23",
  },
  "software-engineer-simple-ai": {
    id: "software-engineer-simple-ai",
    title: "Software Engineer",
    startupId: "simple_ai",
    location: "San Francisco, CA (On-site)",
    type: "Full-time",
    salary: "$130K - $280K + equity",
    description:
      "Simple AI (YC S24, $14M raised) builds voice AI agents that handle enterprise phone operations — support, order intake, lead qualification — for customers like DoorDash and xAI. This is a founding full-stack role; the core work is LLM/voice AI systems, with Ruby on Rails listed among the 'nice to have' stack experience alongside Python, TypeScript, React, PostgreSQL, and AWS. 4+ years of experience.",
    chips: ["AI/ML", "Founding role", "Polyglot"],
    url: "https://jobs.ashbyhq.com/simple-ai/9a5f5694-e066-4087-9a13-b1a62d8d8025",
    postedDate: "2026-06-19",
  },
  "senior-rails-engineer-monami": {
    id: "senior-rails-engineer-monami",
    title: "Senior Rails Engineer",
    companyId: "monami",
    companyName: "Mon Ami",
    companyLogo: "/company_monami.svg",
    location: "Remote (US)",
    type: "Full-time",
    description:
      "Mon Ami is a San Francisco company building software for the aging and disability services sector — the platform that Area Agencies on Aging and public agencies rely on to manage caregivers and deliver senior services. As a Senior Rails Engineer you'll design, build, test, and maintain core product software, lead a defined area of the codebase, and mentor 1-3 junior engineers alongside product managers. The stack is Ruby on Rails, PostgreSQL, Hotwire/Turbo, Stimulus, ViewComponent, Bootstrap, and RSpec, with a heavy emphasis on disciplined testing and code quality. Apply by email to job-srdev@monami.io.",
    chips: ["Fullstack", "Hotwire", "ViewComponent", "Mentorship"],
    url: "https://www.monami.io/jobs/senior-rails-engineer",
    postedDate: "2026-05-01",
  },
  "software-engineer-rails-mudflap": {
    id: "software-engineer-rails-mudflap",
    title: "Software Engineer, Ruby on Rails",
    companyId: "mudflap",
    companyName: "Mudflap",
    companyLogo: "/company_mudflap.png",
    location: "Remote (US, Pacific hours)",
    type: "Full-time",
    salary: "$150K - $250K",
    description:
      "Mudflap (Palo Alto) is a profitable fintech building fuel-payment products for the $800B trucking industry, helping truckers save on fuel and connecting fuel stops with new customers. You'll build and scale the Ruby on Rails payments and transactions platform end-to-end; the posting spans levels from 1+ to 8+ years. Stack: Ruby on Rails, PostgreSQL/AWS Aurora, Vue.js, REST APIs, AWS ECS, CircleCI.",
    chips: ["Fullstack", "Payments", "Vue"],
    url: "https://jobs.ashbyhq.com/mudflap/6d599ccc-4566-4cd3-9721-2273601acba6",
    postedDate: "2026-06-19",
  },
  "staff-software-engineer-rails-platform-mudflap": {
    id: "staff-software-engineer-rails-platform-mudflap",
    title: "Staff Software Engineer, Rails Platform",
    companyId: "mudflap",
    companyName: "Mudflap",
    companyLogo: "/company_mudflap.png",
    location: "Remote (US, Pacific hours)",
    type: "Full-time",
    salary: "$252K - $295K",
    description:
      "You own the health of Mudflap's Rails applications: Rails upgrades, Sidekiq reliability, PostgreSQL query performance and CI. The role is hands-on and sets architecture across engineering teams. The posting asks for 8+ years and deep Rails internals.",
    chips: ["Backend", "Platform", "Sidekiq", "PostgreSQL", "Profitable"],
    url: "https://jobs.ashbyhq.com/mudflap/36e7b9c8-e551-4953-a4f0-23e841ea9d49",
    postedDate: "2026-12-03",
  },
  "software-engineer-authorium": {
    id: "software-engineer-authorium",
    title: "Software Engineer",
    companyId: "authorium",
    companyName: "Authorium",
    companyLogo: "/company_authorium.png",
    location: "Remote (US)",
    type: "Full-time",
    salary: "$120K - $150K + equity",
    description:
      "Authorium is a GovTech SaaS company that unifies procurement, grants, and budgeting for state, local, and federal agencies, on a platform that manages billions in public funds. This foundational role ships versioning systems, approval workflows, and permission models, and helps modularize the core domain of a Ruby on Rails modular monolith. Three-plus years of full-stack experience; Rails and React or Next.js are a plus. The team works AI-first with Cursor and Claude.",
    chips: ["Fullstack", "Packwerk", "AI-native"],
    url: "https://jobs.ashbyhq.com/Authorium/6db2443f-1d6d-4d1a-a86d-b777d6904845",
    postedDate: "2026-10-02",
  },
  "software-engineer-rails-luthor": {
    id: "software-engineer-rails-luthor",
    title: "Software Engineer (Ruby on Rails)",
    companyId: "luthor",
    companyLogo: "/company_luthor.png",
    companyName: "Luthor",
    location: "San Francisco, CA / Remote (US)",
    type: "Full-time",
    salary: "$120K - $180K + equity",
    description:
      "Luthor (YC F24) is an AI-powered marketing-compliance platform for regulated industries — fintechs, banks, and investment advisors — reviewing and enforcing policy on marketing content as it's created. As one of the first full-time engineering hires, you'll work directly with the founding team on the core Ruby on Rails platform; 3+ years of experience. Stack: Ruby on Rails, React, PostgreSQL, JavaScript.",
    chips: ["Fullstack", "AI/ML", "React", "Founding role"],
    url: "https://www.ycombinator.com/companies/luthor/jobs/HKrdhp0-software-engineer",
    postedDate: "2026-06-19",
  },
  "senior-fullstack-rails-prevail": {
    id: "senior-fullstack-rails-prevail",
    title: "Senior Full Stack Developer (Ruby on Rails)",
    companyId: "prevail",
    companyLogo: "/company_prevail.png",
    companyName: "Prevail Legal",
    location: "Remote (US)",
    type: "Full-time",
    salary: "$150K - $180K",
    description:
      "Prevail Legal is an SF legal-tech startup building the legal industry's Testimony Intelligence Platform — remote court reporting, AI-assisted transcription, and testimony management (SOC 2 Type 2, ISO 27001). This senior full-stack role builds end-to-end on a Ruby on Rails monolith with the Hotwire stack, reporting to the CTO; 3-5+ years of Rails. Stack: Ruby on Rails, Stimulus/Hotwire/Importmaps, PostgreSQL, AWS, Docker, WebRTC.",
    chips: ["Fullstack", "Hotwire", "PostgreSQL"],
    url: "https://job-boards.greenhouse.io/prevail/jobs/4553082008",
    postedDate: "2026-06-19",
  },
  "midlevel-fullstack-rails-prevail": {
    id: "midlevel-fullstack-rails-prevail",
    title: "Mid-Level Full Stack Developer (Ruby on Rails)",
    companyId: "prevail",
    companyLogo: "/company_prevail.png",
    companyName: "Prevail Legal",
    location: "Remote (US)",
    type: "Full-time",
    salary: "$120K - $160K",
    description:
      "Prevail Legal is an SF legal-tech startup building a Testimony Intelligence Platform for the legal industry. This mid-level full-stack role builds web applications and new features on a Ruby on Rails monolith (Hotwire stack) in a fully remote setting; 4+ years of Rails.",
    chips: ["Fullstack", "Hotwire"],
    url: "https://job-boards.greenhouse.io/prevail/jobs/4553411008",
    postedDate: "2026-06-19",
  },
  "staff-software-engineer-planning-tracking-github": {
    id: "staff-software-engineer-planning-tracking-github",
    title: "Staff Software Engineer, Issues and Projects",
    companyId: "github",
    companyLogo: "/company_github.png",
    companyName: "GitHub",
    location: "Remote (US)",
    type: "Full-time",
    salary: "$124K - $329.2K",
    description:
      "GitHub.com runs on a Ruby on Rails monolith. This staff engineer joins Planning and Tracking, the team behind GitHub Issues and Projects, and writes mostly React, TypeScript, and Rails, leaning toward the front end and the Copilot features inside Issues. Nine-plus years, with mentoring and code review as part of the job. SF-headquartered, remote across the US.",
    chips: ["Fullstack", "React", "TypeScript", "Mentorship"],
    url: "https://www.github.careers/careers-home/jobs/5580?lang=en-us",
    postedDate: "2026-10-19",
  },
  "full-stack-engineer-generalmedicine": {
    id: "full-stack-engineer-generalmedicine",
    title: "Full-Stack Engineer",
    companyId: "generalmedicine",
    companyName: "General Medicine",
    companyLogo: "/company_generalmedicine.png",
    location: "San Francisco, CA (Hybrid, 3 days)",
    type: "Full-time",
    salary: "$150K - $225K + equity",
    description:
      "General Medicine is building a healthcare store from the founders of PillPack and Amazon Pharmacy, with upfront cash and insurance prices for visits, prescriptions, labs, and imaging. Its engineers are generalists who also write product specs, query SQL, and own QA. The stack is AWS, Ruby on Rails, and Next.js. Four-plus years of full-stack work. Hybrid three days a week at the Spear St office. Series B ($120M, led by a16z).",
    chips: ["Fullstack", "Product Eng", "Next.js"],
    url: "https://jobs.ashbyhq.com/general-medicine/58b11e7a-90b8-4ad2-a2e5-9e0cf168ce5f",
    postedDate: "2026-10-19",
  },
  "software-engineer-infrastructure-generalmedicine": {
    id: "software-engineer-infrastructure-generalmedicine",
    title: "Software Engineer, Infrastructure",
    companyId: "generalmedicine",
    companyName: "General Medicine",
    companyLogo: "/company_generalmedicine.png",
    location: "San Francisco, CA (In person, 3+ days)",
    type: "Full-time",
    salary: "Not disclosed",
    description:
      "Build the platform General Medicine's engineers ship on: AWS infrastructure in CloudFormation, CI/CD, testing infrastructure and internal developer tools. The product runs on Ruby on Rails, Next.js, TypeScript and Postgres, and the role pitches in on full-stack work when needed. Three to ten years of experience. Series B ($120M, led by a16z).",
    chips: ["Infra", "Platform", "DevOps", "Next.js"],
    url: "https://jobs.ashbyhq.com/general-medicine/fd910db8-211a-4a6e-8d32-075b2298538a",
    postedDate: "2026-12-14",
  },
  "senior-software-engineer-ascend": {
    id: "senior-software-engineer-ascend",
    title: "Senior Software Engineer",
    companyId: "ascend",
    companyName: "Ascend",
    companyLogo: "/company_ascend.png",
    location: "San Francisco, CA (On-site)",
    type: "Full-time",
    salary: "$200K - $225K",
    description:
      "Ascend is an all-in-one payments and financial-automation platform for the insurance industry: online customer payments, premium financing, and commission/carrier-payable distribution. The backend is a Ruby on Rails API on Heroku, with a Next.js + TypeScript frontend on Vercel, Tailwind, PostgreSQL, and Redis. ~50+ people across SF and Columbus. (Series B.)",
    chips: ["Backend", "Payments", "Next.js"],
    url: "https://job-boards.greenhouse.io/ascend21/jobs/4460281008",
    postedDate: "2026-06-19",
  },
  "software-engineer-ascend": {
    id: "software-engineer-ascend",
    title: "Software Engineer",
    companyId: "ascend",
    companyName: "Ascend",
    companyLogo: "/company_ascend.png",
    location: "San Francisco, CA (On-site)",
    type: "Full-time",
    salary: "$160K - $200K",
    description:
      "Ascend builds payments and financial-automation software for insurance. This engineer expands the core product, including features, dashboards, and checkout flows, with some customer-facing work. The backend is a Ruby on Rails API on Heroku, with a Next.js and TypeScript frontend. The posting asks for 1 to 3 years of experience, and Ascend is a Series B startup.",
    chips: ["Fullstack", "Payments", "Next.js", "TypeScript"],
    // The posting asks for 1 to 3 years; the title does not say so.
    entryLevel: true,
    url: "https://job-boards.greenhouse.io/ascend21/jobs/5351565008",
    postedDate: "2026-10-23",
  },
  "forward-deployed-engineer-ascend": {
    id: "forward-deployed-engineer-ascend",
    title: "Forward Deployed Engineer",
    companyId: "ascend",
    companyName: "Ascend",
    companyLogo: "/company_ascend.png",
    location: "San Francisco, CA (On-site)",
    type: "Full-time",
    salary: "$170K - $210K",
    description:
      "Ascend builds payments and financial-automation software for insurance, on a Ruby on Rails API with a Next.js and TypeScript frontend. This engineer works with customers, sales and engineering to scope integrations and ship the production code, API integrations and custom features that take each new account live. The posting asks for 3+ years of experience and welcomes engineers new to Rails, and Ascend is a Series B startup.",
    chips: ["Fullstack", "Payments", "TypeScript"],
    url: "https://job-boards.greenhouse.io/ascend21/jobs/5445856008",
    postedDate: "2026-10-24",
  },
  "rails-engineer-decile": {
    id: "rails-engineer-decile",
    title: "Ruby on Rails Engineer (front-end skills)",
    companyId: "decile",
    companyName: "Decile Group",
    companyLogo: "/company_decile.png",
    location: "Remote (US, Pacific overlap)",
    type: "Full-time",
    description:
      "Decile Group runs VC Lab, the leading venture-capital accelerator, and the Decile Hub fund-operations platform. This role is for an experienced Ruby on Rails developer with an emphasis on front-end work, owning projects end-to-end and building directly with the people who use the tools (the interview includes a Rails coding challenge). Must work within a few time zones of Pacific. Palo Alto HQ, remote.",
    chips: ["Fullstack", "Frontend"],
    url: "https://jobs.lever.co/decilegroup/3a1e9b3d-37b0-47d8-a40e-4ea5ac16d06c",
    postedDate: "2026-07-26",
  },
  "software-engineer-middesk": {
    id: "software-engineer-middesk",
    title: "Software Engineer",
    companyId: "middesk",
    companyName: "Middesk",
    companyLogo: "/company_middesk.png",
    location: "San Francisco, CA (Hybrid)",
    type: "Full-time",
    salary: "$148K - $275K + equity",
    description:
      "Middesk is a business-identity-verification fintech (YC, Sequoia, Accel) that helps companies onboard and underwrite other businesses. This full-stack product role builds on a Ruby on Rails + PostgreSQL backend with a React/Redux frontend; all levels welcome. Hybrid in SF, two days per week. (Series B.)",
    chips: ["Fullstack", "React", "PostgreSQL"],
    url: "https://jobs.ashbyhq.com/middesk/e1c6af86-dce1-495f-a710-ad369fd1308c",
    postedDate: "2026-06-19",
  },
  "growth-engineer-middesk": {
    id: "growth-engineer-middesk",
    title: "Growth Engineer",
    companyId: "middesk",
    companyName: "Middesk",
    companyLogo: "/company_middesk.png",
    location: "San Francisco, CA or New York, NY (Hybrid)",
    type: "Full-time",
    salary: "$150K - $230K + equity",
    description:
      "Middesk is hiring its first Growth Engineer, in a small pod that works with Marketing and GTM. You ship in-product trials, self-service onboarding and the middesk.com rebuild on Rails and React, and every project has a number attached.",
    chips: ["Fullstack", "Product Eng", "React", "AI-native"],
    url: "https://jobs.ashbyhq.com/middesk/73212294-da1e-4b58-8e2f-bd807f1b8eff",
    postedDate: "2026-10-28",
  },
  "senior-fullstack-engineer-found": {
    id: "senior-fullstack-engineer-found",
    title: "Staff Software Engineer (Full-Stack)",
    companyId: "found",
    companyName: "Found",
    companyLogo: "/company_found.png",
    location: "San Francisco, CA / New York / Remote (US)",
    type: "Full-time",
    salary: "$210K - $278K",
    description:
      "Found is business banking for the self-employed (founded by ex-Square execs), with banking, tax automation, and expense tracking built on Ruby on Rails. This full-stack role requires production experience with Ruby on Rails or a comparable framework; Stack: Rails, React, Redux, TypeScript, MySQL, Spanner.",
    chips: ["Fullstack", "React", "Payments"],
    url: "https://jobs.ashbyhq.com/found/20795864-e7c3-4836-b5bc-26190f79bed3",
    postedDate: "2026-06-19",
  },
  "staff-software-developer-backerkit": {
    id: "staff-software-developer-backerkit",
    title: "Staff Software Developer",
    companyId: "backerkit",
    companyName: "BackerKit",
    companyLogo: "/company_backerkit.png",
    location: "San Francisco, CA / Remote (US)",
    type: "Full-time",
    salary: "$184K - $235K",
    description:
      "BackerKit runs crowdfunding campaigns on a Rails monolith deployed on Heroku, in place since 2012. This staff role leads frontend patterns inside Rails views, with Hotwire, Turbo and Stimulus. The team pairs, ships several times a day and works 9 to 5 Pacific.",
    chips: ["Fullstack", "Frontend", "Hotwire", "Mentorship"],
    url: "https://jobs.lever.co/backerkit/5b2795ea-d464-4c45-ab2f-fe6bc441d8f1",
    postedDate: "2026-11-02",
  },
  "forward-deployed-engineer-binti": {
    id: "forward-deployed-engineer-binti",
    title: "Forward-Deployed Engineer",
    sponsorId: "binti",
    location: "San Francisco, CA / Seattle, WA / Remote (US)",
    type: "Full-time",
    salary: "$200K - $300K + equity",
    description:
      "Binti builds software for child welfare and social services agencies on Rails. This role designs and ships integrations with agency teams, on site and remote, and fixes the Binti APIs and connectors behind them. Up to 50% travel.",
    chips: ["Backend", "Product Eng", "High compliance"],
    url: "https://jobs.ashbyhq.com/binti/e24659de-2946-4a0e-aef0-7bb5da3bef20",
    postedDate: "2026-11-02",
  },
  "integrations-engineer-binti": {
    id: "integrations-engineer-binti",
    title: "Integrations Engineer",
    sponsorId: "binti",
    location: "San Francisco, CA / Seattle, WA / Remote (US)",
    type: "Full-time",
    salary: "$160K - $300K + equity",
    description:
      "Binti builds software for child welfare and social services agencies on Rails. This role builds integration pipelines and APIs, mostly backend, and works with agency developers on launch. Occasional customer travel.",
    chips: ["Backend", "Data", "High compliance"],
    url: "https://jobs.ashbyhq.com/binti/546ee34b-a6ff-479b-972b-350c94c26426",
    postedDate: "2026-11-02",
  },
  "senior-staff-devops-engineer-binti": {
    id: "senior-staff-devops-engineer-binti",
    title: "Senior/Staff DevOps Engineer",
    sponsorId: "binti",
    location: "San Francisco or Seattle (Hybrid)",
    type: "Full-time",
    salary: "$200K - $300K + equity",
    description:
      "Binti builds software for child welfare and social services agencies on Rails. This role runs and scales the infrastructure under that app, with Pulumi and TypeScript on Google Kubernetes Engine. Experience scaling Rails is preferred.",
    chips: ["DevOps", "Infra", "TypeScript", "High compliance"],
    url: "https://jobs.ashbyhq.com/binti/7dccd274-9e61-47f1-af9d-20017a0f51b9",
    postedDate: "2026-11-02",
  },
  "senior-full-stack-software-engineer-binti": {
    id: "senior-full-stack-software-engineer-binti",
    title: "Senior Full Stack Software Engineer",
    sponsorId: "binti",
    location: "San Francisco or Seattle (Hybrid)",
    type: "Full-time",
    salary: "$200K - $270K + equity",
    description:
      "Binti builds software for child welfare and social services agencies on Rails. This role owns product work end to end, about 60% backend and 40% frontend, on new areas like child intake and community crisis response. The team expects AI tooling in the workflow.",
    chips: ["Fullstack", "Product Eng", "AI-native", "High compliance"],
    url: "https://jobs.ashbyhq.com/binti/6f90e9cd-f38d-4ffd-a677-21d4e1c49b7a",
    postedDate: "2026-11-02",
  },
  "staff-full-stack-software-engineer-binti": {
    id: "staff-full-stack-software-engineer-binti",
    title: "Staff Full Stack Software Engineer",
    sponsorId: "binti",
    location: "San Francisco or Seattle (Hybrid)",
    type: "Full-time",
    salary: "$240K - $300K + equity",
    description:
      "Binti builds software for child welfare and social services agencies on Rails. This role sets technical direction across teams, from a configurable platform layer for scheduling to moving applications between agencies. HIPAA compliance and AI tooling are part of the work.",
    chips: ["Fullstack", "Platform", "AI-native", "High compliance", "Mentorship"],
    url: "https://jobs.ashbyhq.com/binti/99b2d113-1a2f-4aa2-987d-60e83074b6c8",
    postedDate: "2026-11-02",
  },
  "engineering-manager-binti": {
    id: "engineering-manager-binti",
    title: "Engineering Manager / Senior Engineering Manager",
    sponsorId: "binti",
    location: "San Francisco (Hybrid) or Seattle",
    type: "Full-time",
    salary: "$240K - $330K + equity",
    description:
      "Binti builds software for child welfare and social services agencies on Rails. This role leads an engineering team, sets the technical roadmap with product and design, and pushes AI-native development across the platform. The posting asks for 5 to 7 years of management experience.",
    chips: ["Fullstack", "Mentorship", "AI-native", "React", "GraphQL"],
    url: "https://jobs.ashbyhq.com/binti/f7619f00-eea7-4cd8-aa62-d098befb62ce",
    postedDate: "2026-11-10",
  },
  "senior-software-engineer-boon": {
    id: "senior-software-engineer-boon",
    title: "Senior Software Engineer",
    companyId: "boon",
    companyName: "Boon AI",
    companyLogo: "/company_boon.svg",
    location: "Remote (US)",
    type: "Full-time",
    salary: "$140K - $190K + equity",
    description:
      "Boon builds AI agents that do preconstruction estimating from blueprints and bid documents. This role owns features across a Rails product monolith, Python vision services and the LLM agent runtime. Sidekiq and PostgreSQL are in the stack.",
    chips: ["Fullstack", "AI/ML", "Sidekiq", "Polyglot"],
    url: "https://jobs.ashbyhq.com/boon/6cbeff98-b1a6-4d10-ad23-eb0d7a4b4e55",
    postedDate: "2026-11-02",
  },
  "staff-software-engineer-boon": {
    id: "staff-software-engineer-boon",
    title: "Staff Software Engineer",
    companyId: "boon",
    companyName: "Boon AI",
    companyLogo: "/company_boon.svg",
    location: "Remote (US)",
    type: "Full-time",
    salary: "$190K - $250K + equity",
    description:
      "Boon builds AI agents that do preconstruction estimating from blueprints and bid documents. This working architect role sets technical direction across a Rails product monolith, Python vision services and the LLM agent runtime. Sidekiq and PostgreSQL are in the stack.",
    chips: ["Platform", "AI/ML", "Sidekiq", "Polyglot", "Mentorship"],
    url: "https://jobs.ashbyhq.com/boon/98f6a0e3-4bbc-4d58-9701-190de643acbb",
    postedDate: "2026-11-03",
  },
  "senior-fullstack-engineer-edo": {
    id: "senior-fullstack-engineer-edo",
    title: "Senior Full Stack Engineer",
    companyId: "edo",
    companyName: "EDO",
    companyLogo: "/company_edo.png",
    location: "Remote (US)",
    type: "Full-time",
    salary: "$150K - $180K + equity",
    description:
      "EDO is a TV measurement and advertising-analytics platform. This role builds data-visualization and reporting features on a Ruby on Rails backend with a React/TypeScript frontend. Stack: Rails, React/TypeScript, MySQL, Snowflake, AWS. Los Angeles, CA company, remote-US. (Series B.)",
    chips: ["Fullstack", "Data", "React"],
    url: "https://job-boards.greenhouse.io/edo/jobs/5143687007",
    postedDate: "2026-06-20",
  },
  "fullstack-engineer-betterstack": {
    id: "fullstack-engineer-betterstack",
    title: "Full-stack Engineer",
    companyId: "betterstack",
    companyName: "Better Stack",
    companyLogo: "/company_betterstack.png",
    location: "Remote (US)",
    type: "Full-time",
    description:
      "Better Stack is building an AI-native incident-response and observability platform. This full-stack role works on a Ruby on Rails backend with a Vue.js frontend, on PostgreSQL, Redis, ClickHouse, and Redpanda. Remote across North America (US-eligible). (Series A.)",
    chips: ["Fullstack", "Vue", "ClickHouse"],
    url: "https://betterstack.com/careers",
    postedDate: "2026-06-20",
  },
  "lead-engineer-relevant-healthcare": {
    id: "lead-engineer-relevant-healthcare",
    title: "Lead Engineer",
    companyId: "relevanthealthcare",
    companyName: "Relevant Healthcare",
    companyLogo: "/company_relevanthealthcare.png",
    location: "Remote (US)",
    type: "Full-time",
    salary: "$165K - $190K + equity",
    description:
      "Relevant Healthcare is a bootstrapped, profitable ~24-person team building a healthcare-analytics platform for safety-net providers (community health centers). This senior/lead role (5+ years) works across a Ruby on Rails backend with a TypeScript/React frontend, Go, and GraphQL. Fully remote, US/Canada.",
    chips: ["Fullstack", "GraphQL", "Mentorship", "Profitable"],
    url: "https://relevant.healthcare/jobs/lead-engineer/",
    postedDate: "2026-06-20",
  },
  "junior-fullstack-engineer-serpapi": {
    id: "junior-fullstack-engineer-serpapi",
    title: "Junior Fullstack Engineer",
    companyId: "serpapi",
    companyName: "SerpApi",
    companyLogo: "/company_serpapi.png",
    location: "Remote (US)",
    type: "Full-time",
    salary: "$80K - $100K + profit share",
    description:
      "SerpApi is a profitable, bootstrapped API for real-time search-engine results (Google and dozens more), trusted by developers at scale and a Rails Foundation member. This junior full-stack role builds and maintains the product across Ruby, Rails, MongoDB, and JavaScript, deployed on AWS. Remote-first, US-eligible; the team is based in Austin, TX. $80K-$100K base plus profit share.",
    chips: ["Fullstack", "Profitable"],
    url: "https://serpapi.com/careers/junior-fullstack-engineer",
    postedDate: "2026-07-07",
  },

  "software-engineer-recent-grad-kikoff": {
    id: "software-engineer-recent-grad-kikoff",
    title: "Software Engineer, Recent Grad",
    companyId: "kikoff",
    companyName: "Kikoff",
    companyLogo: "/company_kikoff.svg",
    // Featured: a genuinely junior Rails role, the listing applicants ask for most.
    featured: true,
    location: "San Francisco, CA",
    type: "Full-time",
    salary: "$165K",
    description:
      "Kikoff is hiring recent grads onto the engineering team behind its credit-building products, which millions of people use. The backend is Ruby on Rails on AWS with deliberately plain infrastructure; the web and mobile apps are React on Vercel and Flutter. Kikoff is profitable, pre-IPO, and valued as a unicorn; the founders previously built three fintech unicorns. One of the few true new-grad Rails roles in San Francisco.",
    chips: ["Fullstack", "React", "Mentorship", "Profitable"],
    url: "https://job-boards.greenhouse.io/kikoff/jobs/4393822009",
    postedDate: "2026-09-07",
  },
  "software-engineer-new-grad-stripe": {
    id: "software-engineer-new-grad-stripe",
    title: "Software Engineer, New Grad",
    companyId: "stripe",
    companyName: "Stripe",
    companyLogo: "/company_stripe.svg",
    location: "South San Francisco, CA (also Seattle, New York)",
    type: "Full-time",
    salary: "$122K - $134K",
    description:
      "Stripe's new-grad program for engineers with up to 18 months of experience. Stripe works mostly in Java, Ruby, JavaScript, Scala, and Go; Ruby is the language of much of the core payments platform, so a new grad here reads and writes a lot of it. Stripe processes trillions of dollars a year for more than 10 million businesses and ships product upgrades daily.",
    chips: ["Backend", "Payments", "Polyglot", "Mentorship"],
    url: "https://stripe.com/jobs/search?gh_jid=8128744",
    postedDate: "2026-09-07",
  },
  "software-engineer-intern-neuralink": {
    id: "software-engineer-intern-neuralink",
    title: "Software Engineer Intern, Internal Apps",
    companyId: "neuralink",
    companyName: "Neuralink",
    location: "South San Francisco, CA (also Austin, TX)",
    type: "Internship",
    salary: "Not disclosed",
    description:
      "Neuralink interns build the internal software the company runs on: data platforms for neural recordings and device telemetry, the Lab Systems hub and ERP tooling for brain-computer interface design. Ruby on Rails and React with TypeScript are the preferred stack.",
    chips: ["Fullstack", "Data", "React", "TypeScript"],
    url: "https://boards.greenhouse.io/neuralink/jobs/6083322003",
    postedDate: "2026-10-26",
  },
  "junior-software-engineer-corporate-tools": {
    id: "junior-software-engineer-corporate-tools",
    title: "Junior Software Engineer",
    companyId: "corporatetools",
    companyName: "Corporate Tools",
    companyLogo: "/company_corporatetools.png",
    location: "Remote (US) or Post Falls, ID",
    type: "Full-time",
    salary: "$75K",
    description:
      "Corporate Tools, the bootstrapped company behind Registered Agents Inc, hires junior engineers and teaches them Ruby, Rails, and Vue on the job. The team builds new Rails applications and maintains older Rack apps for the company's business-services platform. One year of professional experience or a CS degree; Rails experience is preferred but not required.",
    chips: ["Fullstack", "Vue", "Mentorship", "Profitable"],
    url: "https://www.corporatetools.com/job-postings/engineering-and-development/junior-software-engineer/",
    postedDate: "2026-09-07",
  },
  "staff-backend-engineer-rails-tread": {
    id: "staff-backend-engineer-rails-tread",
    title: "Staff Backend Engineer (Rails)",
    companyId: "tread",
    companyName: "Tread",
    companyLogo: "/company_tread.svg",
    location: "San Francisco, CA / Remote (US)",
    type: "Full-time",
    salary: "$180K - $220K + 0.1%-0.25% equity",
    description:
      "Tread is a Series A, Mucker-backed platform for construction materials logistics, with over $1B in monthly delivered load value and a payments stack that settles about $1B a month in hauler payouts. Engineering is under ten people across backend, frontend, and mobile. The backend is a Rails API on Postgres with React on the web and Flutter on mobile; strong Rails or a comparable framework and a fast ramp.",
    chips: ["Backend", "Payments", "PostgreSQL"],
    url: "https://jobs.ashbyhq.com/tread/c35ad3bd-ee36-433a-9183-17c12f59f3cb",
    postedDate: "2026-09-07",
  },
  "fullstack-engineer-agent-platform-crewai": {
    id: "fullstack-engineer-agent-platform-crewai",
    title: "Senior Full-Stack Engineer, Agent Management Platform",
    companyId: "crewai",
    companyName: "CrewAI",
    companyLogo: "/company_crewai.svg",
    location: "San Francisco, CA (Hybrid)",
    type: "Full-time",
    salary: "Not disclosed",
    description:
      "CrewAI, the multi-agent framework and enterprise platform behind 300M+ agent executions a month, is hiring a frontend-leaning senior engineer for its Agent Management Platform, where teams deploy, monitor and govern agents in production. The stack is React and TypeScript with Rails, Hotwire and PostgreSQL. You also build the Rails models, APIs and background jobs your features need.",
    chips: ["Fullstack", "Frontend", "Hotwire", "React", "TypeScript"],
    url: "https://apply.workable.com/crewai/j/8399D12DB8/",
    postedDate: "2026-09-07",
  },
  "senior-software-engineer-hireart": {
    id: "senior-software-engineer-hireart",
    title: "Senior Software Engineer",
    companyId: "hireart",
    companyName: "HireArt",
    companyLogo: "/company_hireart.svg",
    location: "San Francisco, CA",
    type: "Full-time",
    salary: "$175K - $200K",
    description:
      "HireArt is a roughly 75-person staffing platform for sourcing, employing, and managing contract workers. This senior role works on the core staffing application, a large modular Rails 8.1 monolith with React 18 and some Stimulus and Turbo on the front, PostgreSQL and Redis, deployed on Heroku. Engineers work across the stack and are expected to use AI tools while owning what they ship. Eight to ten years of experience.",
    chips: ["Fullstack", "React", "PostgreSQL"],
    url: "https://www.linkedin.com/jobs/view/4408443566",
    postedDate: "2026-09-07",
  },
  "full-stack-engineer-boldin": {
    id: "full-stack-engineer-boldin",
    title: "Full Stack Engineer",
    companyId: "boldin",
    companyName: "Boldin",
    companyLogo: "/company_boldin.svg",
    location: "Remote (US)",
    type: "Full-time",
    salary: "Not disclosed",
    description:
      "Boldin (formerly NewRetirement), the Mill Valley financial-planning platform that raised a $20M Series A in 2024, is hiring a full-stack engineer on its Time to Value team, the group that shortens the path from signup to a first useful plan. React and TypeScript on the front end, Ruby on Rails on the back end.",
    chips: ["Fullstack", "Product Eng", "React", "TypeScript"],
    url: "https://job-boards.greenhouse.io/boldin/jobs/4312857009",
    postedDate: "2026-09-07",
  },
  "senior-software-engineer-backend-numero": {
    id: "senior-software-engineer-backend-numero",
    title: "Senior Software Engineer, Backend",
    companyId: "numero",
    companyName: "Numero",
    companyLogo: "/company_numero.svg",
    location: "Remote (US)",
    type: "Full-time",
    salary: "$160K - $200K",
    description:
      "Numero builds fundraising software for political campaigns, from city council races to the US Senate, and has helped them raise more than $10B since 2019. The platform is a Ruby on Rails monolith serving TypeScript and React frontends over a GraphQL API, with Sidekiq and RSpec, and the team is now building agents on its own Ruby LLM tooling. Around six years of experience running production systems with real traffic; continental US, with one or two retreats a year in California.",
    chips: ["Backend", "GraphQL", "Sidekiq", "AI-native"],
    url: "https://numeroai.notion.site/senior-software-engineer-backend",
    postedDate: "2026-09-07",
  },
  "senior-software-engineer-ruby-healthie": {
    id: "senior-software-engineer-ruby-healthie",
    title: "Senior Software Engineer (Ruby / Full-Stack)",
    companyId: "healthie",
    companyName: "Healthie",
    companyLogo: "/company_healthie.png",
    location: "Los Angeles, CA or New York (Hybrid)",
    type: "Full-time",
    salary: "$185K - $205K",
    description:
      "Healthie, the API-first EHR and practice-management platform behind more than 40,000 providers, is hiring senior engineers for its Web Engineering team. The work is primarily in the monolith: Rails on the backend with React, TypeScript, and GraphQL on the front. Hybrid in Los Angeles or New York.",
    chips: ["Fullstack", "React", "TypeScript", "GraphQL", "High compliance"],
    url: "https://job-boards.greenhouse.io/healthie/jobs/4410573009",
    postedDate: "2026-10-02",
  },
  "staff-engineer-healthie": {
    id: "staff-engineer-healthie",
    title: "Staff Engineer (Full-Stack)",
    companyId: "healthie",
    companyName: "Healthie",
    companyLogo: "/company_healthie.png",
    location: "Remote (US)",
    type: "Full-time",
    salary: "$205K - $235K",
    description:
      "Healthie is the API-first EHR and practice-management platform behind more than 40,000 providers. This staff role works across the stack in Rails, React, TypeScript and GraphQL. Postgres, Redis and Sidekiq sit underneath, with RSpec and Capybara for tests.",
    chips: ["Fullstack", "Sidekiq", "GraphQL", "TypeScript", "High compliance"],
    url: "https://job-boards.greenhouse.io/healthie/jobs/4439276009",
    postedDate: "2026-10-25",
  },
  "staff-engineer-new-products-healthie": {
    id: "staff-engineer-new-products-healthie",
    title: "Staff Engineer, New Products",
    companyId: "healthie",
    companyName: "Healthie",
    companyLogo: "/company_healthie.png",
    location: "Remote (US)",
    type: "Full-time",
    salary: "$205K - $235K",
    description:
      "You build Healthie's new products from the first version. The stack is Rails, React, TypeScript and GraphQL, with Postgres, Redis and Sidekiq behind it.",
    chips: ["Fullstack", "Product Eng", "Sidekiq", "GraphQL", "High compliance"],
    url: "https://job-boards.greenhouse.io/healthie/jobs/4411077009",
    postedDate: "2026-10-25",
  },
  "senior-software-engineer-ledger-frame": {
    id: "senior-software-engineer-ledger-frame",
    title: "Senior Software Engineer, Ledger Platform",
    companyId: "frame",
    companyName: "Frame",
    companyLogo: "/company_frame.png",
    location: "Los Angeles, CA",
    type: "Full-time",
    salary: "$160K - $220K",
    description:
      "Frame is a compliance-and-payments infrastructure company for regulated industries: one platform that moves money and embeds the compliance around it. The Ledger Platform engineer works primarily in Rails, Go, and TypeScript on systems where correctness is mandatory. Four-plus years with strong Rails and TypeScript; developer-facing APIs and Go are a plus. A sibling role owns the Risk Platform.",
    chips: ["Backend", "Payments", "Go", "TypeScript", "High compliance"],
    url: "https://www.linkedin.com/jobs/view/4457548244",
    postedDate: "2026-09-07",
  },
  "senior-software-engineer-risk-frame": {
    id: "senior-software-engineer-risk-frame",
    title: "Senior Software Engineer, Risk Platform",
    companyId: "frame",
    companyName: "Frame",
    companyLogo: "/company_frame.png",
    location: "Los Angeles, CA",
    type: "Full-time",
    salary: "$160K - $220K",
    description:
      "The second Frame opening builds the risk and compliance systems behind its merchant model: the infrastructure that decides who gets approved, what gets flagged, and how fast the company acts on a signal. Primarily Rails, Go, and TypeScript; four-plus years, with classification pipelines, document processing, and anomaly detection as pluses.",
    chips: ["Backend", "Payments", "Go", "TypeScript", "High compliance"],
    url: "https://www.linkedin.com/jobs/view/4457545293",
    postedDate: "2026-09-07",
  },
  "senior-backend-engineer-endless-commerce": {
    id: "senior-backend-engineer-endless-commerce",
    title: "Senior Backend Engineer",
    companyId: "endlesscommerce",
    companyName: "Endless Commerce",
    location: "Los Angeles, CA / Remote (US)",
    type: "Full-time",
    salary: "Not disclosed",
    description:
      "Endless Commerce, a Pear VC-backed startup, builds multi-channel commerce infrastructure for order management, fulfillment, and integrations. The backend is Ruby on Rails with Sidekiq, PostgreSQL, Redis, and Heroku, and this role develops the services and APIs behind it. Five-plus years of backend work with a strong emphasis on Rails; remote accepted.",
    chips: ["Backend", "Sidekiq", "PostgreSQL"],
    url: "https://jobs.ashbyhq.com/Pear-VC/342c6a70-57be-4e51-955a-54cc8246ed9d",
    postedDate: "2026-09-07",
  },
  "senior-software-engineer-tern": {
    id: "senior-software-engineer-tern",
    title: "Senior Software Engineer",
    companyId: "tern",
    companyName: "Tern",
    companyLogo: "/company_tern.svg",
    location: "Remote (US)",
    type: "Full-time",
    salary: "$175K - $200K + equity",
    description:
      "Tern is building the operating system for travel advisors, a $127B industry that is 98 percent small businesses, and ships every week. It is a Ruby on Rails application with a Hotwire front end on Postgres, hosted on Heroku and moving to Google Cloud. Engineers move across squads: data models, Hotwire UI, background jobs, integrations, mobile. Series A ($13M, 2025), AI-native and low-ego by its own description.",
    chips: ["Fullstack", "Hotwire", "PostgreSQL", "AI-native"],
    url: "https://jobs.ashbyhq.com/tern/e17bad73-201e-41e7-8ba4-77840288f078",
    postedDate: "2026-09-07",
  },
  "senior-mobile-engineer-tern": {
    id: "senior-mobile-engineer-tern",
    title: "Senior Mobile Engineer",
    companyId: "tern",
    companyName: "Tern",
    companyLogo: "/company_tern.svg",
    location: "Remote (US)",
    type: "Full-time",
    salary: "$180K - $210K + equity",
    description:
      "Tern is building the advisor mobile app from scratch and you own it end to end: the native shell, embedded web views and the Rails APIs underneath. The main app is Rails with Hotwire on Postgres. You ship every week and set the release, crash reporting and on-call patterns.",
    chips: ["Mobile", "Backend", "Hotwire", "AI-native"],
    url: "https://jobs.ashbyhq.com/tern/91ed12b4-b785-4b84-8154-e62bcf08e9ca",
    postedDate: "2026-10-27",
  },
  "staff-engineer-ai-tooling-tern": {
    id: "staff-engineer-ai-tooling-tern",
    title: "Staff Engineer, R&D AI Tooling",
    companyId: "tern",
    companyName: "Tern",
    companyLogo: "/company_tern.svg",
    location: "Remote (US)",
    type: "Full-time",
    salary: "$225K - $250K + equity",
    description:
      "You ship in Tern's Rails codebase every week and build the agents, skills and MCP tooling that make the whole team faster. The role includes teaching and pairing, and pushing toward agentic overnight workflows. It suits someone with a public record on agentic development.",
    chips: ["Platform", "AI/ML", "Hotwire", "AI-native", "Mentorship"],
    url: "https://jobs.ashbyhq.com/tern/208e151d-469b-4efa-8fce-af3aeee050c3",
    postedDate: "2026-10-27",
  },
  "ai-native-forward-deployed-engineer-tread": {
    id: "ai-native-forward-deployed-engineer-tread",
    title: "AI Native Forward Deployed Engineer",
    companyId: "tread",
    companyName: "Tread",
    companyLogo: "/company_tread.svg",
    location: "San Francisco, CA / Remote (US)",
    type: "Full-time",
    salary: "$120K - $160K + equity + bonus",
    description:
      "You work with construction materials customers on site, then ship the fix in Tread's codebase the same day: a Rails API with GraphQL and React. Expect integrations, implementation and a customer meeting to shipped outcome in under a week. Two or more years of engineering and some travel.",
    chips: ["Product Eng", "Backend", "GraphQL", "React", "AI-native"],
    url: "https://jobs.ashbyhq.com/tread/cac3ce33-3ee7-4736-9209-43a0220821f1",
    postedDate: "2026-10-27",
  },
  "staff-engineer-automation-healthie": {
    id: "staff-engineer-automation-healthie",
    title: "Staff Engineer, Automation",
    companyId: "healthie",
    companyName: "Healthie",
    companyLogo: "/company_healthie.png",
    location: "Remote (US)",
    type: "Full-time",
    salary: "$190K - $220K",
    description:
      "You are a founding engineer on Automate by Healthie, the event pipeline, triggers, actions and builder that let clinics automate workflows. The platform is Rails with Postgres and Sidekiq. Retries, idempotency and failure visibility are the core of the work.",
    chips: ["Backend", "Product Eng", "Sidekiq", "PostgreSQL", "Founding role"],
    url: "https://job-boards.greenhouse.io/healthie/jobs/4438089009",
    postedDate: "2026-10-27",
  },
  "lead-engineer-ai-platform-circle": {
    id: "lead-engineer-ai-platform-circle",
    title: "Lead Engineer, AI Platform",
    companyId: "circle",
    companyName: "Circle",
    companyLogo: "/company_circle.png",
    location: "Remote (US, and worldwide)",
    type: "Full-time",
    salary: "$170K + equity",
    description:
      "Circle's AI Quality team builds the evaluation pipelines, observability, and diagnostics that show whether the platform's AI agents work and where they break. This lead is hands-on in the code and manages the team. Ruby on Rails is the production system the agents are built on, with Python for the evaluation side. Seven-plus years shipping production software, ideally LLM agents that take real actions. U.S.-benchmarked pay globally, 35 days of paid time off, two company retreats a year.",
    chips: ["AI/ML", "Platform", "Polyglot", "Mentorship"],
    url: "https://jobs.ashbyhq.com/circle/19c93928-5816-4056-bac6-513fe64ef55f",
    postedDate: "2026-10-19",
  },
  "lead-engineer-member-growth-circle": {
    id: "lead-engineer-member-growth-circle",
    title: "Lead Engineer, Member Growth",
    companyId: "circle",
    companyName: "Circle",
    companyLogo: "/company_circle.png",
    location: "Remote (US, and worldwide)",
    type: "Full-time",
    salary: "$162K + equity",
    description:
      "Circle's Growth team owns analytics and member onboarding. This lead stays hands-on in the Rails code and manages a small team of tenured engineers. The work covers ClickHouse analytics, LLM-powered answers about a business's data, and the path from sign-up to an active member. Seven-plus years on Rails, React and TypeScript.",
    chips: ["Fullstack", "Data", "ClickHouse", "React", "Mentorship"],
    url: "https://jobs.ashbyhq.com/circle/c5813a45-dc1d-452c-9961-a303d902b69c",
    postedDate: "2026-11-07",
  },
  "software-engineer-application-platform-figma": {
    id: "software-engineer-application-platform-figma",
    title: "Software Engineer, Application Platform",
    companyId: "figma",
    companyName: "Figma",
    companyLogo: "/host_figma.png",
    location: "San Francisco, CA or Remote (US)",
    type: "Full-time",
    salary: "$235K - $376K",
    description:
      "Figma's Application Platform team owns the large Ruby application behind its REST APIs, async jobs and workflow orchestration. You build shared frameworks for other backend engineers, move REST APIs from Sinatra toward Rails and improve the job platform. Five-plus years of engineering, three-plus of them in Ruby.",
    chips: ["Platform", "Backend", "Sidekiq", "Mentorship"],
    url: "https://boards.greenhouse.io/figma/jobs/6242561004?gh_jid=6242561004",
    postedDate: "2026-11-07",
  },
  "software-engineer-backend-folio": {
    id: "software-engineer-backend-folio",
    title: "Software Engineer, Backend",
    companyId: "folio",
    companyName: "Folio",
    companyLogo: "/company_folio.png",
    location: "Remote (US, Eastern-adjacent preferred)",
    type: "Full-time",
    salary: "Not disclosed",
    description:
      "Folio is building B2B commerce infrastructure for hospitality, starting with hotels, and raised a $14M Series A from Thrive in 2025. Folio is a Ruby on Rails app on Postgres, with TypeScript Node automations and Elasticsearch on AWS. This backend role is for a specialist in server-side design and APIs with eight-plus years on teams that shipped. Remote-first, with quarterly stays at partner hotels. Full-stack and forward-deployed variants of the role are open on the same board.",
    chips: ["Backend", "TypeScript", "PostgreSQL"],
    url: "https://jobs.ashbyhq.com/folio/ec3a9689-27fc-418c-8834-e29708798dfd",
    postedDate: "2026-09-07",
  },
  "software-engineer-forward-deployed-folio": {
    id: "software-engineer-forward-deployed-folio",
    title: "Software Engineer, Forward Deployed",
    companyId: "folio",
    companyName: "Folio",
    companyLogo: "/company_folio.png",
    location: "Remote (US, Eastern-adjacent preferred)",
    type: "Full-time",
    salary: "Not disclosed",
    description:
      "Folio's forward-deployed engineer leads implementations with hotel partners, integrating with their ERP and property management tools. The codebase is a Ruby on Rails app with TypeScript Node automations on AWS. You build reusable integration patterns that shorten hotel onboarding.",
    chips: ["Fullstack", "Product Eng", "Hotwire", "TypeScript"],
    url: "https://jobs.ashbyhq.com/folio/ebdaec3d-721e-4420-aa76-a00c61512630",
    postedDate: "2026-10-24",
  },
  "software-engineer-product-fullstack-folio": {
    id: "software-engineer-product-fullstack-folio",
    title: "Software Engineer, Product (Full Stack)",
    companyId: "folio",
    companyName: "Folio",
    companyLogo: "/company_folio.png",
    location: "Remote (US, Eastern-adjacent preferred)",
    type: "Full-time",
    salary: "Not disclosed",
    description:
      "Folio's full-stack generalist role: equally at home in Ruby on Rails and Hotwire as in TypeScript, React, and Node, building the hotel-facing product from spark to shipped. Eight-plus years as a senior contributor on early-stage teams; founders welcome.",
    chips: ["Fullstack", "Product Eng", "Hotwire", "React"],
    url: "https://jobs.ashbyhq.com/folio/4e0d63c1-1ec8-4e67-9ec3-b07b2ddcfd61",
    postedDate: "2026-09-07",
  },
  "principal-software-engineer-koala-health": {
    id: "principal-software-engineer-koala-health",
    title: "Principal Software Engineer, AI & Platform",
    companyId: "koalahealth",
    companyName: "Koala Health",
    companyLogo: "/company_koalahealth.svg",
    location: "Remote (US)",
    type: "Full-time",
    salary: "$150K - $160K",
    description:
      "Koala Health delivers pet medications in presorted pouches and raised a Series B in 2025. The principal engineer is the technical leader across the engineering org: expert-level Ruby on Rails, distributed systems, APIs, data modeling, and cloud, with ten-plus years operating production-scale systems.",
    chips: ["Backend", "Platform", "AI/ML", "Mentorship"],
    url: "https://jobs.lever.co/koalahealth/542a9701-b4f9-4440-97f9-f6a7679e6aa0",
    postedDate: "2026-09-07",
  },
  "full-stack-engineer-ruby-react-reveal": {
    id: "full-stack-engineer-ruby-react-reveal",
    title: "Full Stack Engineer (Ruby / React)",
    companyId: "revealtech",
    companyName: "Reveal Technology",
    companyLogo: "/company_revealtech.png",
    location: "Remote (US)",
    type: "Full-time",
    salary: "$150K - $185K + equity",
    description:
      "Reveal Technology builds software for public-safety and defense users at the tactical edge, and raised a $30M Series B led by Ballistic Ventures in 2025. This engineer owns the core web applications and the APIs behind mobile apps that must work disconnected, low-bandwidth, and fully offline: high-performance Ruby on Rails APIs, modern React, and hard data-synchronization problems. A second Rails and React full-stack role, on the data-platform team, is on the same board.",
    chips: ["Fullstack", "Backend", "React", "High compliance"],
    url: "https://jobs.lever.co/revealtech/b84a511d-d0f6-4430-b599-c990fc9f84b3",
    postedDate: "2026-10-02",
  },
  "senior-software-engineer-tremendous": {
    id: "senior-software-engineer-tremendous",
    title: "Senior Software Engineer",
    companyId: "tremendous",
    companyName: "Tremendous",
    companyLogo: "/company_tremendous.png",
    location: "Remote (US)",
    type: "Full-time",
    salary: "$150K - $280K + equity",
    description:
      "Tremendous lets 20,000 organizations, including Atlassian, MIT, and United Way, send payouts and gift cards to millions of recipients worldwide. It is profitable with no outside investors, fully remote, high-documentation, and low-meeting. Ruby on Rails and React (or a similar JavaScript framework), PostgreSQL, Google Cloud. An Engineering Manager role ($250K to $300K) is open on the same stack.",
    chips: ["Fullstack", "Payments", "React", "PostgreSQL", "Profitable"],
    url: "https://jobs.ashbyhq.com/tremendous/bbcd8882-3fff-40c3-a376-63cc99b737ef",
    postedDate: "2026-09-07",
  },
  "engineering-manager-tremendous": {
    id: "engineering-manager-tremendous",
    title: "Engineering Manager",
    companyId: "tremendous",
    companyName: "Tremendous",
    companyLogo: "/company_tremendous.png",
    location: "Remote (US)",
    type: "Full-time",
    salary: "$250K - $300K + equity",
    description:
      "Tremendous is hiring an engineering manager for its payouts platform: Ruby on Rails, TypeScript and React, PostgreSQL, Google Cloud. Eight-plus years of engineering with at least two leading a team as a manager or tech lead, in a profitable, bootstrapped, fully remote company.",
    chips: ["Fullstack", "Payments", "Mentorship", "Profitable"],
    url: "https://jobs.ashbyhq.com/tremendous/36365a33-9969-44f7-a8da-7ff24f386c34",
    postedDate: "2026-09-07",
  },
  "senior-software-engineer-rails-corporate-tools": {
    id: "senior-software-engineer-rails-corporate-tools",
    title: "Senior Software Engineer (Ruby on Rails)",
    companyId: "corporatetools",
    companyName: "Corporate Tools",
    companyLogo: "/company_corporatetools.png",
    location: "Remote (US)",
    type: "Full-time",
    salary: "Up to $185K",
    description:
      "Corporate Tools, the bootstrapped, investor-free company behind Registered Agents Inc, is hiring senior Rails engineers to peel monolith code into well-organized architecture across its business-services platform. Advanced ActiveRecord and Sequel, new Rails apps alongside older Rack apps, Vue on the front. A mid-level Software Engineer ($90K to $140K) and a Junior role are on the same page.",
    chips: ["Backend", "Fullstack", "Vue", "Profitable"],
    url: "https://www.corporatetools.com/job-postings/engineering-and-development/senior-software-engineer-ruby-on-rails/",
    postedDate: "2026-09-07",
  },
  "senior-site-reliability-engineer-order-co": {
    id: "senior-site-reliability-engineer-order-co",
    title: "Senior Site Reliability Engineer",
    companyId: "orderco",
    companyName: "Order.co",
    companyLogo: "/sponsor_orderco.png",
    location: "Remote (US)",
    type: "Full-time",
    salary: "$175K - $200K",
    description:
      "Order.co is a B2B purchasing and payments platform that manages about half a billion dollars in annual customer spend, founded in 2016 in New York with $75M raised. This role sits on the Platform team and owns reliability for the systems the product runs on: SLOs and error budgets, incident response and root-cause analysis, Kubernetes and AWS, Terraform, CI/CD, and Datadog or OpenTelemetry for observability. The services you keep up are Ruby and Ruby on Rails; the automation around them is written in Python, Go, Bash or Ruby. You also mentor junior and mid-level engineers. Order.co engineers are speaking at SF Ruby 2026 about agentic Rails in production.",
    chips: ["Platform", "DevOps", "Terraform", "Polyglot"],
    url: "https://ats.rippling.com/orderco/jobs/16354b9c-297b-4d3d-9cc1-c1d05989254e",
    postedDate: "2026-10-23",
  },
  "staff-software-engineer-quantic": {
    id: "staff-software-engineer-quantic",
    title: "Staff Software Engineer",
    companyId: "quantic",
    companyName: "Quantic School of Business and Technology",
    companyLogo: "/company_quantic.svg",
    location: "Remote (US)",
    type: "Full-time",
    salary: "Not disclosed",
    description:
      "Quantic is an accredited online business school built on its own interactive learning platform, with content authoring tools, an AI tutor and advisor, and student networking. This staff role moves across the platform: five-plus years of Ruby on Rails in production, data modeling, SQL profiling, PostgreSQL, and five-plus years of JavaScript and React; Kubernetes and Helm are a plus. Series A ($15M, 2022).",
    chips: ["Fullstack", "Backend", "React", "PostgreSQL"],
    url: "https://www.linkedin.com/jobs/view/4465578261",
    postedDate: "2026-10-02",
  },
  "full-stack-software-engineer-goodbill": {
    id: "full-stack-software-engineer-goodbill",
    title: "Full Stack Software Engineer",
    companyId: "goodbill",
    companyName: "Goodbill",
    companyLogo: "/company_goodbill.png",
    location: "Remote (US)",
    type: "Full-time",
    salary: "Not disclosed",
    description:
      "Goodbill uses AI and software to cut hospital costs for 5,000-plus employers and 250,000 patients, and was named one of TIME's Best Inventions of 2023; investors include Eniac, Maveron, and Reach Capital. The stack is Ruby, HTML, CSS, and JavaScript with Rails, SCSS, and Hotwire. They want someone who has worked at a pre-seed to Series A startup before.",
    chips: ["Fullstack", "Hotwire"],
    url: "https://builtin.com/job/full-stack-software-engineer/8898000",
    postedDate: "2026-09-07",
  },
  // FastRuby.io (OmbuLabs) is an Emerald sponsor of SF Ruby 2026 (path 1).
  "rails-engineer-contractor-fastruby": {
    id: "rails-engineer-contractor-fastruby",
    title: "Software Engineer Contractor (Ruby on Rails)",
    companyId: "fastruby",
    companyName: "FastRuby.io (OmbuLabs)",
    companyLogo: "/sponsor_fastruby.png",
    location: "Remote (4-hour overlap with US Eastern)",
    type: "Contract",
    salary: "Not disclosed",
    description:
      "OmbuLabs, the team behind FastRuby.io, is a boutique Rails agency of about 25 people that runs Rails upgrades, code audits, and feature work for clients of every size. Senior contractors work 20 to 30 hours a week on client projects in Ruby, Rails, RSpec, PostgreSQL, React, and Heroku, with pairing and code review. Remote from anywhere with four hours of overlap with US Eastern time. FastRuby.io is an Emerald sponsor of SF Ruby 2026.",
    chips: ["Backend", "Fullstack", "PostgreSQL"],
    url: "https://www.ombulabs.ai/jobs/software-engineer-contractor",
    postedDate: "2026-10-02",
  },
  "senior-backend-engineer-mode-mobile": {
    id: "senior-backend-engineer-mode-mobile",
    title: "Sr. Backend Engineer",
    companyId: "mode-mobile",
    companyName: "Mode Mobile",
    location: "Remote (US)",
    type: "Full-time",
    salary: "Not disclosed",
    description:
      "Mode builds mobile apps and data products that reach over 100M monthly users. This senior engineer takes ownership of production Rails backends, with Sidekiq jobs, PostgreSQL and third-party integrations. The team is remote-first and expects AI coding tools in daily work.",
    chips: ["Backend", "Sidekiq", "PostgreSQL", "Mobile", "AI-native"],
    url: "https://job-boards.greenhouse.io/modemobile/jobs/8811988002",
    postedDate: "2026-11-05",
  },
  "staff-software-engineer-secureframe": {
    id: "staff-software-engineer-secureframe",
    title: "Staff Software Engineer",
    companyId: "secureframe",
    companyName: "Secureframe",
    location: "Remote (US)",
    type: "Full-time",
    salary: "$260K – $320K",
    description:
      "Secureframe automates security and compliance for thousands of businesses. This staff engineer leads design and architecture for core parts of the Ruby application, including large-scale integrations and public APIs, and mentors other engineers. The posting asks for six-plus years of Ruby.",
    chips: ["Backend", "Platform", "Mentorship", "High compliance"],
    url: "https://jobs.ashbyhq.com/secureframe/81ccedff-6453-4e1e-bfe8-d25550cfbc78",
    postedDate: "2026-11-05",
  },

  /* ─────────────────────────────────────────────────────────────────
   * OUT OF ICP SCOPE — verified-open Ruby/Rails roles removed because they
   * fall outside the job board's ICP (experienced Ruby dev in the US, in
   * California if in-office). International roles and in-office roles outside
   * CA are excluded. Junior US roles are kept. (Removed June 19, 2026.)
   *
   * Outside the US:
   *   AI Squared — Backend Engineer (SDE2), India
   *     https://job-boards.greenhouse.io/aisquared/jobs/4422754006
   *   Fin (Intercom) — Senior Product Engineer, Dublin
   *     https://job-boards.greenhouse.io/intercom/jobs/6386428
   *   Fin (Intercom) — Senior Product Engineer, London
   *     https://job-boards.greenhouse.io/intercom/jobs/5107681
   *   Fin (Intercom) — Senior Software Engineer, Dublin
   *     https://job-boards.greenhouse.io/intercom/jobs/5082494
   * In-office outside CA:
   *   Chime — Senior Ruby Full-Stack SWE, Disputes Intake, Chicago
   *     https://careers.chime.com/jobs/8499443002
   *   Chime — Senior Software Engineer, Chicago
   *     https://careers.chime.com/jobs/8400999002
   *   NexHealth — Software Engineer, Seattle
   *     https://www.nexhealth.com/careers/open-positions?gh_jid=6014570004
   * ───────────────────────────────────────────────────────────────── */

  /* ─────────────────────────────────────────────────────────────────
   * PENDING SPONSORSHIP — verified-open Ruby/Rails roles held back because
   * the company is past the paid threshold (Series C+, PE-owned, acquired,
   * public, or $1B+) and has not hosted an SF Ruby meetup or sponsored the
   * conference. Publish once they host or sponsor. Rebuilt September 7,
   * 2026 from a full sweep: aggregators (LinkedIn guest search, hiring.cafe,
   * Built In, Wellfound, HN, jobs.rubyonrails.org), search-engine sweeps of
   * the Greenhouse/Ashby/Lever/Workday/Rippling/Workable domains, and the
   * boards of ~230 known Ruby companies (about 190 had no qualifying role:
   * no Ruby, intl-only, non-CA onsite, or no engineering openings). Every
   * URL below was live on Sep 7. Roles are CA onsite/hybrid or US-remote and
   * name Ruby/Rails as a primary technology; junior roles are excluded here
   * because they qualify on their own (path 2).
   *
   * Rechecked October 2, 2026: 32 closed roles were dropped (Block, Amazon
   * ART19, Handshake, Spring Health, Renew Financial, Kajabi, Mitratech,
   * SimplePractice, The RealReal, KnowBe4, PAR, Kalkomey, SRS Acquiom, HST
   * Pathways and Mode Mobile have nothing left here; Scribd, brightwheel,
   * Strava, Calendly, Fleetio, GitLab, Huntress, PrizePicks, Upstart and
   * Atlassian lost one or more roles). Shopify became a Travel sponsor on
   * Sep 8, but Travel and Community tiers do not qualify a company for the
   * board, so its roles stay here. The Workday links
   * (FuzeRx, Triumph) could not be re-verified by API and were kept.
   *
   * Rechecked October 19, 2026 by ATS API and page content: 18 closed or
   * ineligible roles were dropped and one replaced. Stripe, Braze, Fleetio, Caribou,
   * Freshworks, AppFolio, Brightline, Brightside, Beam and Beacon/99Pledges
   * have nothing left here (Beacon's posting is now a Canada-only Lead
   * Engineer). GitLab lost four roles, Stitch Fix and GiveCampus one each.
   * Scribd's Everand Core role closed and its open Growth Platform role
   * replaced it. Triumph's Workday pages still could not be verified by API
   * and were kept; FuzeRx was confirmed open by API. Atlassian DX now also
   * lists Backend, Senior Backend and Fullstack SWE roles naming Ruby (not
   * added here).
   *
   * Rechecked November 3, 2026 by ATS API and page content: 17 closed roles
   * dropped. Motive, Stitch Fix and GiveCampus were replaced by their reposted
   * roles. Taskrabbit, Equinix, Internet Brands, FuzeRx, Triumph, Fluxx and
   * Chronograph have nothing left here. FuzeRx's new Principal role lists no
   * California location. Babylist, GitLab, Calendly, Shopify and brightwheel each
   * lost roles and keep others.
   *
   * Of the June 19 list: Block Product Platform, Fleetio Integrations, both
   * Tines roles, Scribd SWE II and Instacart Customers Back End have closed
   * (Tines now has no Rails eng role; Instacart US roles list Ruby only as
   * one of "Java, Ruby, Python, or similar"). Handshake, Flexport and
   * Calendly are still open; Flexport is dropped because Rails is only "a
   * plus" behind Java/Spring.
   *
   * Added December 16, 2026
   *   Fleetio (Series D, $450M, Mar 2025)
   *     Senior Product Engineer, Parts — remote US/CA/MX, Rails and Postgres core stack — https://job-boards.greenhouse.io/fleetio/jobs/5327805007
   *
   * Added December 9, 2026
   *   brightwheel (Series C 2021, ~$600M) — remote US, Rails + Sidekiq backend
   *     Senior AI SWE, Product (2+ yrs, reposted) — $133K–$189K — https://jobs.ashbyhq.com/brightwheel/42cd2fe8-0578-44b1-88a5-e57a58c8a796
   *
   * Added December 4, 2026
   *   Affinity (Series C+)
   *     Staff SWE — SF hybrid, Ruby and PostgreSQL back end with React, $193.8K–$280K — https://jobs.ashbyhq.com/affinity.co/2fe0aaee-21c3-4dac-914b-59161cc044d3
   *
   * Added November 26, 2026
   *   Affinity (Series C+)
   *     Senior Engineering Manager, Core — SF hybrid or US remote, hands-on, Ruby and PostgreSQL back end, $190K–$275K — https://jobs.ashbyhq.com/affinity.co/e21e7884-1325-4d08-8739-dd89ff273c2a
   *
   * Added December 12, 2026
   *   Braze (NASDAQ: BRZE)
   *     Senior SWE I, Product Partnerships — SF, Ruby and Rails with React, $140.4K–$232.2K — https://job-boards.greenhouse.io/braze/jobs/8226920
   *   Handshake (Series F, $3.5B)
   *     Staff SWE, Pay, Trust and Safety — SF or NYC, $254K–$317.5K, Rails and TypeScript — https://jobs.ashbyhq.com/handshake/cc0876a4-3f7e-4b3e-ba31-08f1ceb39deb
   *
   * Added November 7, 2026
   *   Omada Health (NASDAQ: OMDA; a 2025 sponsor, not 2026)
   *     Senior Engineering Manager, Co-Intelligent Coaching — remote US, hands-on, Rails and Python, $176K–$253K by zone — https://job-boards.greenhouse.io/omadahealth/jobs/8318929
   *   Braze (NASDAQ: BRZE)
   *     Senior SWE I, Core Objects — SF, large Ruby monolith, $128.8K–$232.2K — https://job-boards.greenhouse.io/braze/jobs/8249744
   *
   * Added November 6, 2026
   *   Wealthbox (Sixth Street majority investment, 2025)
   *     Senior SWE — remote US, 5+ yrs, Rails and React — https://jobs.ashbyhq.com/wealthbox/5bcced88-d658-427d-9434-4d0313fbc17e
   *     SWE — remote US, 2+ yrs, Rails and React, Ruby can be learned on the job — https://jobs.ashbyhq.com/wealthbox/90ff39fb-c6de-4b6f-bef5-9012f0453daf
   *   Fleetio (Series D, $450M, Mar 2025)
   *     Senior SWE, Developer Enablement — remote US/CA/MX, 5+ yrs Rails, public API — https://job-boards.greenhouse.io/fleetio/jobs/5282141007
   *     Senior Platform Engineer (Infrastructure) — remote US, scaling the Rails stack (repost) — https://job-boards.greenhouse.io/fleetio/jobs/5283554007
   *   Braze (NASDAQ: BRZE)
   *     Staff SWE, Messaging Experience — SF hybrid, Rails and React — https://job-boards.greenhouse.io/braze/jobs/8350523
   *     Senior SWE I, Product Partnerships — SF hybrid, Ruby and Rails with React, $128.8K–$209.4K — https://job-boards.greenhouse.io/braze/jobs/8473586
   *   GitLab (NASDAQ: GTLB)
   *     Intermediate Fullstack Engineer, Subscription Lifecycle — remote US, Rails required, $115.2K–$194.4K — https://job-boards.greenhouse.io/gitlab/jobs/8922249002
   *
   * Added November 4, 2026
   *   Fleetio (Series D, $450M, Mar 2025)
   *     Senior Forward Deployed Engineer — remote US/CA/MX, 5+ yrs Rails and React — https://job-boards.greenhouse.io/fleetio/jobs/5217902007
   *     Senior Platform Engineer — remote US, scaling the Rails stack — https://job-boards.greenhouse.io/fleetio/jobs/5257520007
   *     Senior SWE, Marketplace — remote US/CA/MX, Rails and React — https://job-boards.greenhouse.io/fleetio/jobs/5253664007
   *   Homebase (Series C+)
   *     Principal Engineer, Core Product — SF hybrid, Ruby/Rails background — https://jobs.ashbyhq.com/homebase/d1e4d213-868d-45bf-827a-98ee351b8957
   *
   * Added November 3, 2026
   *   Stripe (private; $90B+ valuation)
   *     Staff Full Stack SWE, Link Consumer Preference — SF, Ruby APIs beside React/GraphQL — https://job-boards.greenhouse.io/stripe/jobs/8257354
   *     Staff SWE, Link Consumer Identity — SF, Java, Ruby and TypeScript — https://job-boards.greenhouse.io/stripe/jobs/8304788
   *   Block (NYSE: XYZ)
   *     Engineering Manager, Finance & Supply Chain — Bay Area, Rails and Go — https://job-boards.greenhouse.io/block/jobs/5451225008
   *     Senior SWE, Employee Experience Engineering — Bay Area, React or Rails — https://job-boards.greenhouse.io/block/jobs/5453088008
   *     SWE, Program Engineering — Bay Area, Rails and Sidekiq beside Java/Kotlin — https://job-boards.greenhouse.io/block/jobs/5427880008
   *   Braze (NASDAQ: BRZE)
   *     Staff SWE, User Targeting — SF hybrid, large Ruby monolith — https://job-boards.greenhouse.io/braze/jobs/8238548
   *   ButterflyMX (Series D 2021, FTV Capital growth round 2025)
   *     Principal AI-Native SWE — remote US, Rails, TypeScript, MongoDB — https://jobs.ashbyhq.com/butterflymx/7810fd75-c722-4596-8b43-b2db3da4f490
   *
   * California, onsite or hybrid
   *   Neuralink (Series E, ~$9B, Jun 2025)
   *     SWE, Robot Manufacturing — South SF, $135K–$216K, "Our stack is Ruby on Rails and React/TypeScript"
   *     https://boards.greenhouse.io/neuralink/jobs/7655221003
   *   Atlassian, DX team (NASDAQ: TEAM; DX acquired Jan 2026)
   *     Senior Fullstack SWE, DX — SF or remote US — https://www.atlassian.com/company/careers/details/26664
   *   Apollo.io (Series D 2023, $1.6B)
   *     Staff SWE (was Principal SWE) — SF hybrid, $315K–$473K — https://job-boards.greenhouse.io/apolloio/jobs/6134562004
   *     Senior SWE — SF hybrid, $195K–$358K — https://job-boards.greenhouse.io/apolloio/jobs/6118319004
   *     Senior SWE, Builder Studio — remote US, Rails + Node backend, TypeScript/React — https://job-boards.greenhouse.io/apolloio/jobs/6226635004
   *   Motive (S-1 withdrawn Sep 2026 after $1.3B+ General Catalyst financing)
   *     Staff Platform Engineer, AI — SF hybrid, "Golang, Ruby on Rails, and Python services"
   *     https://job-boards.greenhouse.io/gomotive/jobs/8371597002
   *     Software Engineer, Platform IOT — SF hybrid, $135K–$185K, services in Go and Ruby — https://job-boards.greenhouse.io/gomotive/jobs/8950900002
   *   Strava ($2.2B, May 2025; Ruby/Scala/Go backend)
   *     Staff Engineer, Core Services Platform — SF/remote — https://jobs.ashbyhq.com/strava/daf4c971-6a2b-48e0-aafe-afc6af47e3a1
   *   Roadie (UPS-owned; Go and Rails backend)
   *     Full Stack Engineer — remote US, React + Go/Rails — https://job-boards.greenhouse.io/roadie/jobs/8757433002
   *     Senior SWE, Backend — remote US, Go or Rails — https://job-boards.greenhouse.io/roadie/jobs/8786983002
   *   Modern Treasury (Series C 2021, $2B+)
   *     Software Engineer — SF, $120K–$240K (2+ yrs; borderline junior) — https://jobs.ashbyhq.com/moderntreasury/f2ff4c9c-0c2f-4bb8-b446-77cab281126a
   *     SWE, Infrastructure — remote US, $150K–$250K — https://jobs.ashbyhq.com/moderntreasury/bac5287c-66a1-4954-ab55-1c4c545a8ede
   *   Scribd (Spectrum Equity growth round)
   *     SWE II (Fullstack), Growth Platform — SF, $132.5K–$184K in CA, Rails + React/TypeScript
   *     https://jobs.ashbyhq.com/ScribdInc/15d3b241-e147-4d20-a1a2-ed28f2c75fae
   *     Staff Backend Engineer (Payments and Billing) — SF, Ruby preferred — https://jobs.ashbyhq.com/ScribdInc/469270ab-5517-400a-884d-afc85a3821b3
   *     Staff SWE, Core Everand — SF, Ruby preferred — https://jobs.ashbyhq.com/ScribdInc/22bd49ee-9857-4c62-baf6-f1f05b0f2522
   *   Handshake (Series F, $3.5B)
   *     Senior SWE, Employer — SF, $220K–$250K, Rails, Go or Python — https://jobs.ashbyhq.com/Handshake/6c051742-6154-440c-81ac-67b3adbac79e
   *     Senior SWE, Growth — SF, $225K–$250K, Rails, GraphQL, React — https://jobs.ashbyhq.com/Handshake/b99dd0a6-11f9-4d42-b8f7-970c32d4cd75
   *   Omnissa (KKR since 2024; ex-VMware EUC)
   *     Senior Full Stack Developer, Java or Ruby on Rails — Mountain View hybrid, $176K–$270K
   *     https://www.omnissa.com/careers/jobs/usa-senior-full-stack-developer-java-or-ruby-rails/
   *   Babylist (Series C 2021; Emeryville; $750M revenue)
   *     Senior SWE — remote US, $202K–$252K — https://job-boards.greenhouse.io/babylist/jobs/5987289004
   *     Staff SWE — $234K–$291K — https://job-boards.greenhouse.io/babylist/jobs/6103791004
   *   Upstart (NASDAQ: UPST; San Mateo) — remote US, $167K–$231K
   *     Senior SWE, White Label Platform — https://careers.upstart.com/jobs?gh_jid=8039664
   *     Senior SWE, Marketplace Optimization — https://careers.upstart.com/jobs?gh_jid=8056243
   *     SWE, Distribution Platform (Ruby or Kotlin) — $142K–$196K — https://careers.upstart.com/jobs?gh_jid=7917372
   *   Stitch Fix (NASDAQ: SFIX; SF) — remote US
   *     Lead Engineer, Order Management — https://www.stitchfix.com/careers/jobs?gh_jid=8346421
   *   AppFolio (NASDAQ: APPF; Goleta; Remote Hub - San Francisco) — $138.4K–$190.3K
   *     Sr. SWE, Accounting Payables — https://jobs.ashbyhq.com/appfolio/9e164e69-c496-4b38-a347-c47e44125fbb
   *     Sr. SWE, Affordable Housing — https://jobs.ashbyhq.com/appfolio/318fc041-82ff-4a53-8594-be6fca1a391d
   *     Sr. SWE, Platform Permissions (Rails, Go or React) — https://jobs.ashbyhq.com/appfolio/bc5f616c-a213-47c2-8d9d-9f3b37c38338
   *     Sr. SWE, Resident Onboarding (Rails or Go) — https://jobs.ashbyhq.com/appfolio/9dc3275e-7140-4f09-a327-3c783077f65c
   *     Sr. SWE, Leasing — https://jobs.ashbyhq.com/appfolio/2d0c874a-a67b-4f82-9096-11d7ee5200cd
   *     Staff SWE, Leasing ($167.2K–$229.9K) — https://jobs.ashbyhq.com/appfolio/6185a879-4761-4331-beb6-99fac5300847
   *     Staff SWE, Owner / Investor (Rails or Go; $167.2K–$229.9K) — https://jobs.ashbyhq.com/appfolio/25fa3475-ae8f-4d0f-8292-84ba8757fe2c
   *     Sr. SWE, Investor/Owner (Rails, React, MySQL; remote hub in SF) — https://jobs.ashbyhq.com/appfolio/3d24c44b-3ba6-400b-8499-a784eadab6ae
   *
   * US-remote, headquartered elsewhere
   *   1Password / Kolide (Series A+ Forbes Cloud 100, $6.8B) — Remote US/Canada, $123K–$172K
   *     Developer, Device Trust Reliability — https://jobs.ashbyhq.com/1password/443f9ef6-13a7-4edb-ace5-16be7e630041
   *   Shopify (NYSE: SHOP; Travel sponsor 2026, which does not qualify) — Remote Americas
   *     Software Engineers — https://www.shopify.com/careers/software-engineers_ea5811c0-0353-4468-a1a5-0ef776748b31
   *     EM, Ruby and Rails Infrastructure — https://www.shopify.com/careers/engineering-manager-ruby-and-rails-infrastructure_0536bba4-c326-4416-935e-9401c9ea4482
   *   GitLab (NASDAQ: GTLB) — remote US, $139K–$282K by level
   *     Staff Fullstack (Ruby/Vue), Monetization — https://job-boards.greenhouse.io/gitlab/jobs/8739391002
   *     Staff Backend, Developer Experience — https://job-boards.greenhouse.io/gitlab/jobs/8490477002
   *   Huntress (Series D 2024, $1.55B) — remote US
   *     Principal SWE, SIEM — $215K–$240K — https://job-boards.greenhouse.io/huntress/jobs/7776837003
   *     Staff SWE, ESPM Platform — $200K–$220K — https://job-boards.greenhouse.io/huntress/jobs/7774959003
   *     Staff SWE, ISPM Platform — https://job-boards.greenhouse.io/huntress/jobs/7774957003
   *   Calendly (~$3B) — remote US, $187K–$272K
   *     Full Stack Engineer, Trust and Safety (Rails, Node or Go) — $172K–$227K — https://job-boards.greenhouse.io/calendly/jobs/8895903002
   *   Omada Health (NASDAQ: OMDA since Jun 2025; a 2025 sponsor, not 2026) — remote US
   *     Senior SWE, Solutions Engineering — $179K–$224K — https://job-boards.greenhouse.io/omadahealth/jobs/8202172
   *     Staff SWE — $176K–$253K by zone, Rails + React — https://job-boards.greenhouse.io/omadahealth/jobs/8257928
   *     EM, Member Experience — $156K–$224K by zone — https://job-boards.greenhouse.io/omadahealth/jobs/8246941
   *     Senior EM, Member Experience — $176K–$253K by zone — https://job-boards.greenhouse.io/omadahealth/jobs/8211130
   *   Kikoff (unicorn, profitable) — SF, $244K–$292K
   *     Senior Fullstack Engineer, User Retention and App Ecosystem (Rails, React, Flutter) — https://job-boards.greenhouse.io/kikoff/jobs/4429802009
   *     Senior Software Engineer (Rails, React, Flutter) — $244K–$292K — https://job-boards.greenhouse.io/kikoff/jobs/4508874009
   *   ID.me (late-stage, Series E) — Mountain View, CA onsite, $194K–$253K
   *     Staff Engineer, Wallet Authentication (Rails and Java, Sidekiq) — https://job-boards.greenhouse.io/idme/jobs/8180762003
   *   CompanyCam (Lincoln, NE; a 2025 sponsor, not 2026) — remote US
   *     Senior SWE (Ruby on Rails), reopened Oct 23 — https://jobs.ashbyhq.com/companycam/76838979-40c4-4d4c-81e6-976ed7b6ee78
   *   Kin Insurance (unicorn) — remote US
   *     SWE, Back-End Focus — $110K–$127K, Rails + TypeScript — https://jobs.ashbyhq.com/kin/56db2161-84b4-42ab-b1c6-adae6c1f325c
   *     Staff SWE — $165K–$200K — https://jobs.ashbyhq.com/kin/4b5dfc81-2f36-42d5-8ce1-7efc1d330f9f
   *     Senior SWE, Back-End — $122K–$153K (posted Oct 2025) — https://jobs.ashbyhq.com/kin/2b57a949-a4bb-440f-a170-eda3ccf49b6c
   *   CentralReach (Roper Technologies, 2025)
   *     Sr. SWE, Ruby on Rails — remote US, $120K–$180K — https://job-boards.greenhouse.io/centralreach/jobs/4396809009
   *   PrizePicks (Allwyn majority, Jan 2026) — remote
   *     Senior Back End Engineer (Rails & Go) — $175K–$185K — https://prizepicks.com/position?gh_jid=7768364003
   *     Gamification Senior SWE (Rails) — https://prizepicks.com/position?gh_jid=7984095003
   *     Gamification SWE III (Rails) — $145K–$155K — https://prizepicks.com/position?gh_jid=7984091003
   *     Senior SWE (Ruby on Rails), Social — $175K–$185K — https://job-boards.greenhouse.io/prizepicks/jobs/7990264003
   *   HHAeXchange (Hg, 2021)
   *     Sr. SWE, ROR — remote US, $110K–$125K — https://jobs.lever.co/hhaexchange/e56acb41-8b08-4541-9fa8-025faed5b7a5
   *   Andela (Series E 2021, $1.5B)
   *     Staff Fullstack Engineer — North America remote, "proprietary Ruby on Rails ecosystem" — https://jobs.ashbyhq.com/andela/9829c4f1-548f-4ef9-b4a2-c0ba2e11b90c
   *   ApartmentIQ (Susquehanna Growth Equity round, $25M, Aug 2026; profitable, $30M+ raised)
   *     Senior SWE, Applications — remote US, Rails API + React — https://job-boards.greenhouse.io/apartmentiq/jobs/8069494
   *     Staff SWE — remote US, Ruby + Python + Terraform — https://job-boards.greenhouse.io/apartmentiq/jobs/8116176
   *   GiveCampus (Silversmith growth equity 2022)
   *     Senior SWE, Online Giving (General Interest) — remote US — https://job-boards.greenhouse.io/givecampus/jobs/4409577009
   *   brightwheel (Series C 2021, ~$600M) — remote US, Rails + Sidekiq backend
   *     Senior AI SWE, Product — $133K–$189K — https://jobs.ashbyhq.com/brightwheel/96f73905-30e4-4921-a71d-09360237ebb4
   *     Senior EM, Product — $194K–$263K — https://jobs.ashbyhq.com/brightwheel/b8543eb2-9f6e-4955-94fd-f02e013bf618
   *     Principal AI SWE, Platform — $194K–$263K — https://jobs.ashbyhq.com/brightwheel/7ef0532b-77fd-4f79-a6d5-360cc4273f41
   *
   * Borderline, not held (Ruby is one of several primary languages, or the
   * role is migrating off Rails): Envoy MTS Fullstack, Poshmark Sr SWE Cloud
   * Platform, Hinge Health Sr Backend/Full Stack (Node-first), Instacart Sr
   * EM Enterprise Fulfillment, Rightway Sr SWE (new services in Node),
   * Snapsheet SRE (Rails "strong preference"), Rhino Sr SWE (Rails "a big
   * plus"), Flexport Autonomous Freight (Rails "a plus"), Coinbase/Airbnb
   * (language lists), Twitch SE I Payments (Go/Ruby/Java/C++), Bold Penguin
   * and Decisiv (aggregator-only, could not be verified), Apex Dental
   * (email-apply, no ATS).
   * ───────────────────────────────────────────────────────────────── */

  /* ─────────────────────────────────────────────────────────────────
   * ARCHIVED — closed listings without active Ruby/Rails replacements
   * ─────────────────────────────────────────────────────────────────
   *
   * ── November 3, 2026 audit ──
   * Gusto's two roles are 404s on Greenhouse and WindBorne's is off its Ashby board.
   * Neither company has an equivalent open Rails role in scope. PEO Benefits closed
   * between the audit and the production recheck the same day. Numero's Wellfound
   * link died, so that listing now points at Numero's own careers page.
   * "staff-software-engineer-ai-voice-gusto": { url: "https://job-boards.greenhouse.io/gusto/jobs/7673999", postedDate: "2026-09-04" },
   * "staff-software-engineer-peo-benefits-gusto": { url: "https://job-boards.greenhouse.io/gusto/jobs/7982781", postedDate: "2026-10-25" },
   * "lead-software-engineer-gov-platforms-windborne": { url: "https://jobs.ashbyhq.com/windborne-systems/c461fe44-524c-4f3b-b7dc-2ea3047d11e0", postedDate: "2026-07-07" },
   *
   * ── November 2026 audit ──
   * Found by the job archive: on /jobs, gone from the board. All nine confirmed
   * against the ATS APIs.
   * Replaced: Checkr MVR and Circle AI Platform were reposted under new ids, so
   * their listings only changed URL. Gusto Pro Integrations became Payroll
   * Platform, and Chime Senior SWE, Cards became Tech Lead Manager, Cards.
   * "senior-software-engineer-mvr-checkr": { url: "https://job-boards.greenhouse.io/checkr/jobs/8301231", postedDate: "2026-10-23" },
   * "lead-engineer-ai-platform-circle": { url: "https://jobs.ashbyhq.com/circle/cb085d54-568c-46b3-829f-b18885c6cda2", postedDate: "2026-10-19" },
   * "staff-software-engineer-gusto-pro-integrations-gusto": { url: "https://job-boards.greenhouse.io/gusto/jobs/8208432", postedDate: "2026-10-24" },
   * "senior-software-engineer-cards-chime": { url: "https://boards.greenhouse.io/chime/jobs/8770314002", postedDate: "2026-10-23" },
   * Removed with no equivalent: AngelList's generalist role (its Accounting and
   * Payments roles stay listed; Nova Product asks for TypeScript and names no
   * Ruby). Instrumentl and Smartleaf have no engineering openings. Fathom's Ashby
   * board, which fathom.ai links to, is empty.
   * "senior-software-engineer-angellist": { url: "https://www.angellist.com/careers/9adf9ccb-61c1-4a75-bf00-03f39fea8f09", postedDate: "2026-06-19" },
   * "senior-fullstack-instrumentl": { url: "https://jobs.lever.co/Instrumentl/6fa7b6d7-7e64-429a-80ea-4f70469d7584", postedDate: "2026-06-19" },
   * "backend-engineer-fathom": { url: "https://jobs.ashbyhq.com/fathom.video/50323c12-96b2-4e6a-b8ea-98f21ea6e960", postedDate: "2026-07-14" },
   * "full-stack-engineer-fathom": { url: "https://jobs.ashbyhq.com/fathom.video/01619869-e031-464c-b3b3-7674f10a77f6", postedDate: "2026-10-24" },
   * "software-engineer-feature-team-smartleaf": { url: "https://jobs.ashbyhq.com/smartleaf/56df975e-5099-4f28-b7aa-d43c7f553e85", postedDate: "2026-10-02" },
   * Browser check of the 22 listings on sites the archive cannot read. CrewAI's
   * role closed and its Senior role replaced it in place. Fabric's posting is
   * gone, and its similar open role is Canada, Python/Django. Karias Health's
   * LinkedIn posting no longer accepts applications, and we found no careers page.
   * Goodbill stays for now: Built In still offers Apply, but the page's job data
   * expired September 1, so recheck it next audit.
   * "fullstack-engineer-agent-platform-crewai": { url: "https://apply.workable.com/crewai/j/0AB5665160/", postedDate: "2026-09-07" },
   * "senior-software-engineer-virtual-care-fabric": { url: "https://jobs.gem.com/fabrichealth/am9icG9zdDqV7PZiNlESJ_NyY6XaHrfH", postedDate: "2026-09-07" },
   * "senior-software-engineer-karias-health": { url: "https://www.linkedin.com/jobs/view/4454299285", postedDate: "2026-09-07" },
   *
   * ── Ruled out by hand, November 2026 ──
   * ID.me — Software Engineer II, Developer Portal (New Grad / Early Career),
   * Greenhouse id 8011089003. Entry-level, but the backend is mainly Java with
   * legacy Ruby services. The scan skips any id in this file, so it stays out
   * of the candidates issue.
   * Avochato — Frontend Developer (React/TypeScript), Greenhouse id 4500844003.
   * A React role where Rails experience is only a plus. It was listed on
   * November 2, 2026 and taken down the same day.
   *
   * ── August 2026 audit ──
   * Stepful — 4 of 6 listings closed (absent from the Ashby open-jobs API).
   * Remaining Stepful equivalents are NYC-hybrid only (geo-ineligible); the two
   * open ones (Staff PE 1, Senior PE 1) are already on the board.
   * "staff-software-engineer-1-stepful":  { url: "https://jobs.ashbyhq.com/stepful/1bcc5add-aebd-46c8-8bcc-3bcf60dda70e", postedDate: "2026-06-19" },
   * "senior-software-engineer-1-stepful": { url: "https://jobs.ashbyhq.com/stepful/0441f421-a1b2-4561-9284-50e0621db3ba", postedDate: "2026-06-19" },
   * "senior-software-engineer-2-stepful": { url: "https://jobs.ashbyhq.com/stepful/227ebf1e-4d95-46cb-9b52-f7e6677db180", postedDate: "2026-06-19" },
   * "senior-product-engineer-2-stepful": { url: "https://jobs.ashbyhq.com/stepful/128da2c1-041e-41ab-a82a-5bb95e766f76", postedDate: "2026-06-19" },
   *
   * BackerKit — jobs.rubyonrails.org posting returns HTTP 410 Gone; Lever board
   * empty. No replacement.
   * "staff-software-developer-backerkit": { url: "https://jobs.rubyonrails.org/jobs/32638-staff-software-developer-backerkit", postedDate: "2026-06-20" },
   *
   * Hudu — Ashby board has only a non-eng role (Account Executive). No Rails
   * replacement.
   * "ruby-on-rails-engineer-hudu": { url: "https://jobs.ashbyhq.com/hudu/da7eb34e-cd78-4db1-9bf1-7c7fba710825", postedDate: "2026-07-07" },
   *
   * Persona — Online Data Stores role closed (Ashby API). The closest same-company
   * role (Senior SWE, Resilience) names no languages, failing the Rails-confirmation
   * bar, so it was not swapped in. Persona still has 1 open role on the board.
   * "senior-software-engineer-online-data-stores-persona": { url: "https://jobs.ashbyhq.com/persona/4dcc5ffd-2f9c-4f15-8865-a0629fff6b70", postedDate: "2026-08-02" },
   *
   * Beyond Finance — no Ruby/Rails openings on their careers page (April 2026)
   * "engineering-manager-beyondfinance": {
   *   id: "engineering-manager-beyondfinance",
   *   title: "Engineering Manager - Servicing",
   *   sponsorId: "beyondfinance",
   *   url: "https://job-boards.greenhouse.io/beyondfinance/jobs/7317522",
   *   postedDate: "2025-01-04",
   * },
   *
   * CompanyCam — Senior Software Engineer (Rails) and Agentic Systems roles closed,
   * replaced with single Staff Software Engineer (Ruby on Rails) listing
   * "senior-software-engineer-companycam": {
   *   url: "https://companycam.com/job?gh_jid=7498739003",
   *   postedDate: "2024-11-20",
   * },
   * "senior-software-engineer-data-companycam": {
   *   url: "https://companycam.com/job?gh_jid=7500627003",
   *   postedDate: "2024-11-20",
   * },
   * "senior-software-engineer-agentic-companycam": {
   *   url: "https://companycam.com/job?gh_jid=7505187003",
   *   postedDate: "2024-11-20",
   * },
   *
   * CompanyCam — Staff Software Engineer (Ruby on Rails, gh_jid=7692268003) closed
   * (May 2026). Greenhouse API confirms only Senior SE Beam remains as the
   * Rails-relevant CompanyCam role. No Staff Rails replacement on the board.
   * "staff-software-engineer-rails-companycam": {
   *   url: "https://companycam.com/job?gh_jid=7692268003",
   *   postedDate: "2026-04-27",
   * },
   *
   * Omada — old Software Engineer II Enterprise role closed, no SE II replacement
   * "software-engineer-ii-enterprise-omada": {
   *   url: "https://grnh.se/czywk5ol1us",
   *   postedDate: "2025-01-13",
   * },
   * "software-engineer-ii-member-omada": {
   *   url: "https://grnh.se/v7xgwvjf1us",
   *   postedDate: "2025-01-13",
   * },
   *
   * Omada — Senior SE Member Engineering re-listed under new ID 7822840
   * "senior-software-engineer-member-omada-7711461": {
   *   url: "https://job-boards.greenhouse.io/omadahealth/jobs/7711461",
   *   postedDate: "2026-04-27",
   * },
   *
   * Thatch — Engineering Manager role no longer open
   * "engineering-manager-thatch": {
   *   url: "https://thatch.com/jobs/engineering-manager-4973468008",
   *   postedDate: "2025-01-13",
   * },
   * "software-engineer-foundations-thatch": {
   *   url: "https://thatch.com/jobs/software-engineer-foundations-4615090008",
   *   postedDate: "2025-01-13",
   * },
   * "software-engineer-product-thatch": {
   *   url: "https://thatch.com/jobs/software-engineer-product-4614620008",
   *   postedDate: "2025-01-13",
   * },
   *
   * Gusto — Staff and Senior Staff roles closed; replaced with Pay Group Principal
   * and Entity Management Sr Staff
   * "staff-software-engineer-gusto": {
   *   url: "https://job-boards.greenhouse.io/gusto/jobs/5034679",
   *   postedDate: "2025-01-16",
   * },
   * "senior-staff-software-engineer-gusto": {
   *   url: "https://job-boards.greenhouse.io/gusto/jobs/5933602?gh_src=ih272kl21us",
   *   postedDate: "2025-01-16",
   * },
   *
   * Gusto — Principal Contractors Payroll closed, replaced with Principal Money Group
   * "principal-software-engineer-gusto": {
   *   url: "https://job-boards.greenhouse.io/gusto/jobs/6447954?gh_src=ih272kl21us",
   *   postedDate: "2025-01-16",
   * },
   *
   * Chime — Senior SE Application and Language Frameworks closed,
   * replaced with Senior SE Secure Cards
   * "senior-software-engineer-chime": {
   *   url: "https://careers.chime.com/en/jobs/8141073002/senior-software-engineer-application-and-language-frameworks/",
   *   postedDate: "2025-01-13",
   * },
   *
   * Whop — Staff Software Engineer, Backend (gh_jid=4250926007) closed.
   * As of May 2026, Whop's Greenhouse board has collapsed to a single generic
   * "Engineering" catch-all (gh_jid=5133646007) covering "Hardcore /
   * Design / Business savvy" engineer archetypes — no Rails-specific listing
   * "staff-software-engineer-whop": {
   *   sponsorId: "whop",
   *   url: "https://careers.whop.com/?gh_jid=4250926007",
   *   postedDate: "2026-02-22",
   * },
   *
   * StackBlitz / bolt.new — Senior Rails role closed; no Rails openings as of May 2026
   * (current eng listings are Front-End / Full Stack / Applied AI only)
   * "senior-software-engineer-rails-boltnew": {
   *   url: "https://job-boards.greenhouse.io/stackblitz/jobs/4006004009?gh_src=fk3cln2c9us",
   *   postedDate: "2025-01-13",
   * },
   *
   * Persona — explicit "Software Engineer, Ruby on Rails" listing no longer
   * exists; Rails work happens in Resilience and Security teams (the latter
   * is kept above)
   * "software-engineer-rails-persona": {
   *   url: "https://jobs.ashbyhq.com/persona/748ae6d9-fa4f-46b4-8232-943ead83e5e0",
   *   postedDate: "2026-02-22",
   * },
   *
   * Cactus (oncactus) — YC posting 404s; company has 0 jobs on YC and asks
   * applicants to email join@oncactus.com directly
   * "senior-rails-ai-engineer-cactus": {
   *   startupId: "cactus",
   *   url: "https://www.ycombinator.com/companies/oncactus/jobs/EQeRwos-senior-ruby-on-rails-ai-engineer",
   *   postedDate: "2026-01-13",
   * },
   *
   * Omada — Senior SE (Enterprise) closed (June 2026 audit); replaced with
   * Senior Software Engineer (id 7137954), same contracting/eligibility/billing scope
   * "senior-software-engineer-enterprise-omada": {
   *   url: "https://job-boards.greenhouse.io/omadahealth/jobs/7685483",
   *   postedDate: "2026-04-27",
   * },
   *
   * Gusto — Principal SWE Money Group closed (June 2026 audit); replaced with
   * Staff SWE Payments / Risk (id 7822587). No Principal Money Group role open.
   * "principal-software-engineer-money-group-gusto": {
   *   url: "https://job-boards.greenhouse.io/gusto/jobs/7654934",
   *   postedDate: "2026-05-10",
   * },
   *
   * Omada — Staff Software Engineer (id 7915113) closed (June 18, 2026 audit);
   * GH API 404. No Staff-tier Rails role open. Replaced with Senior Software
   * Engineer, Assurance (id 7997294), Omada's agentic-systems/AI-transformation team.
   * "staff-software-engineer-omada": {
   *   url: "https://job-boards.greenhouse.io/omadahealth/jobs/7915113",
   *   postedDate: "2026-05-15",
   * },
   *
   * Chime — Senior SE Secure Cards (id 8322470002) closed (June 18, 2026 audit);
   * URL returns HTTP 200 but renders an empty shell, role gone from the live board.
   * Replaced with Senior Ruby Full-Stack SWE, Disputes Intake (id 8499443002).
   * "senior-software-engineer-secure-cards-chime": {
   *   url: "https://careers.chime.com/en/jobs/8322470002/senior-software-engineer-secure-cards/",
   *   postedDate: "2026-05-10",
   * },
   *
   * Persona — Software Engineer, Security (Ashby 06ce6de8) closed (July 1, 2026
   * audit); gone from the live Ashby board. That was the Rails-preferred security
   * SWE. Replaced in-place with Software Engineer, Data Products (Ashby 9d501850),
   * a $130-220K Rails full-stack role on Persona's data platform application layer.
   * "software-engineer-security-persona": {
   *   url: "https://jobs.ashbyhq.com/persona/06ce6de8-8541-4dfd-9c09-3e467d5f91bb",
   *   postedDate: "2026-04-27",
   * },
   *
   * CompanyCam — Software Engineer II, Integrations (Greenhouse 7728259003) closed
   * (July 1, 2026 audit); GH boards-api 404. CompanyCam's live board has no
   * Ruby/Rails software role (only ML Computer Vision and a Senior Infrastructure
   * Engineer that lists Ruby merely as a scripting skill). Removed, no replacement.
   * "software-engineer-ii-companycam": {
   *   sponsorId: "companycam",
   *   url: "https://job-boards.greenhouse.io/companycam/jobs/7728259003",
   *   postedDate: "2026-06-05",
   * },
   *
   * Verse Medical — Senior/Staff Full Stack Engineer (workatastartup 79906)
   * still OPEN (July 1, 2026 audit) but off-stack: the role's requirements and
   * "Our Team & Our Tools" list are Python/Flask + TypeScript/React + Postgres,
   * and the skill chips drop Ruby entirely. Ruby/Rails survives only in a generic
   * company-wide tech-stack footer. No longer a genuine Rails role; removed.
   * "senior-staff-fullstack-versemedical": {
   *   companyId: "versemedical",
   *   url: "https://www.workatastartup.com/jobs/79906",
   *   postedDate: "2026-06-19",
   * },
   *
   * PlanetScale — Software Engineer, Surfaces (Greenhouse 4091110009) closed
   * (July 1, 2026 audit); GH boards-api 404. Surfaces was PlanetScale's Rails
   * dashboard team. The remaining open SWE roles (Insights, Neki Orchestration,
   * PlanetScale Postgres) are Go-primary and list Ruby only as "or similar," so
   * none qualifies as a Ruby/Rails role for this board. Removed, no replacement.
   * "software-engineer-surfaces-planetscale": {
   *   sponsorId: "planetscale",
   *   url: "https://job-boards.greenhouse.io/planetscale/jobs/4091110009",
   *   postedDate: "2026-06-19",
   * },
   *
   * Gusto — Staff SWE Payments / Risk (Greenhouse 7822587) closed (July 7, 2026
   * audit); GH boards-api 404. Replaced in-place with Senior Staff SWE, Money
   * Group (id 7654934), Gusto's money-movement / lending / financial-accounts org.
   * "staff-software-engineer-payments-risk-gusto": {
   *   sponsorId: "gusto",
   *   url: "https://job-boards.greenhouse.io/gusto/jobs/7822587",
   *   postedDate: "2026-06-05",
   * },
   *
   * WindBorne — Software Engineer, Operational Systems closed (July 7, 2026
   * audit); careers URL 404s and the role is gone from /open-roles. Replaced
   * in-place with Lead Software Engineer, Gov Platforms (same Rails + Python +
   * Rust + Postgres stack, Redwood City / remote-US).
   * "software-engineer-operational-systems-windborne": {
   *   companyId: "windborne",
   *   url: "https://windbornesystems.com/careers/software-engineer---operational-systems",
   *   postedDate: "2026-07-01",
   * },
   *
   * ── July 26, 2026 audit ──────────────────────────────────────────
   *
   * Omada — "Senior Software Engineer" (GH 7137954, contracting/eligibility/
   * billing) closed; GH boards-api 404. Replaced in-place with Senior Software
   * Engineer, Core Systems & Integrations (GH 8051562), same backend/data-
   * integrations scope, confirmed Rails (AWS, Ruby, Rails, Postgres, GraphQL).
   * "senior-software-engineer-omada": {
   *   url: "https://job-boards.greenhouse.io/omadahealth/jobs/7137954",
   *   postedDate: "2026-06-05",
   * },
   *
   * Decile Group — "Senior Ruby on Rails Engineer" (Lever 4804b6c2) closed;
   * replaced in-place with the current "Ruby on Rails Engineer w/ front-end
   * skills" (Lever 3a1e9b3d), same VC Lab / Decile Hub Rails codebase, Palo
   * Alto / Pacific-remote.
   * "senior-rails-engineer-decile": {
   *   url: "https://jobs.lever.co/decilegroup/4804b6c2-0ba8-4a1b-8024-84c8ab95fb2f",
   *   postedDate: "2026-06-19",
   * },
   *
   * Better Stack — jobs.rubyonrails.org aggregator posting (28439) expired
   * (HTTP 410). The Full-stack Engineer role is still open on the company site;
   * URL updated in-place to https://betterstack.com/careers (Typeform apply, no
   * per-role permalink). Listing kept.
   *
   * Natural — Core Payments Engineer removed. Role still open (natural.co →
   * natural.com domain migration, SF, seed), but the current public posting no
   * longer names Ruby/Rails anywhere (all "rails" are payment rails); Rails not
   * substantiated from the live source, so it's no longer a genuine Rails role.
   * "core-payments-engineer-natural": {
   *   companyId: "natural",
   *   url: "https://www.natural.com/careers/core-payments-engineer",
   *   postedDate: "2026-06-19",
   * },
   *
   * Levelpath — "Software Engineer, Ruby on Rails (Backend)" (Ashby 140eb34a)
   * closed. Levelpath's live board has no US Rails role: the remaining SF roles
   * (Forward Deployed Engineer, Integrations Engineer) don't mention Ruby/Rails,
   * and the only Rails/full-stack role is in Riga, Latvia (out of geo). Removed.
   * "software-engineer-rails-levelpath": {
   *   companyId: "levelpath",
   *   url: "https://jobs.ashbyhq.com/levelpath/140eb34a-a723-4b29-9cda-b894c01c67f3",
   *   postedDate: "2026-06-19",
   * },
   *
   * True Link Financial — "Senior Software Engineer" (Ashby 79a24a30) closed.
   * Only a "Senior Front End Engineer" (React) and a Principal Product Designer
   * remain open — no Rails backend/full-stack equivalent. Removed.
   * "senior-software-engineer-truelink": {
   *   companyId: "truelink",
   *   url: "https://jobs.ashbyhq.com/truelinkfinancial/79a24a30-5f5a-4147-a5c2-c35e24f56802",
   *   postedDate: "2026-06-19",
   * },
   *
   * Nomad (Nomad Labs Inc, guaranteed-rent fintech) — aggregator posting (28550)
   * expired (HTTP 410). Ashby board (org "nomad") now lists only a non-eng
   * Applications Coordinator; no Rails role open. Removed, no replacement.
   * "senior-software-engineer-ii-nomad": {
   *   companyId: "nomad",
   *   url: "https://jobs.rubyonrails.org/jobs/28550-senior-software-engineer-ii-nomad",
   *   postedDate: "2026-06-20",
   * },
   *
   * MxU — aggregator posting (34946) expired (HTTP 404). mxu.com is a parked
   * domain; the real site (getmxu.com) has no careers page and no open role.
   * Removed, no durable URL to point to.
   * "senior-product-engineer-mxu": {
   *   companyId: "mxu",
   *   url: "https://jobs.rubyonrails.org/jobs/34946-senior-product-engineer-mxu",
   *   postedDate: "2026-07-07",
   * },
   */

  /* ---- September 4, 2026 audit ---- */
  // fullstack-engineer-reset: Reset - Ashby board is empty (company is posting no roles at all)
  //   "fullstack-engineer-reset": {
  //     id: "fullstack-engineer-reset",
  //     title: "Full Stack Engineer",
  //     startupId: "reset",
  //     location: "Remote (US)",
  //     type: "Full-time",
  //     salary: "$150K - $180K + equity",
  //     description:
  //       "Reset is a public benefit corp building earned-wage access (EWA) for everyday Americans — fee-free access to pay you've already earned, before payday. Unlike consumer EWA apps that go direct-to-consumer, Reset embeds directly into the credit unions and community banks people already trust, pairing daily income access with automated cashflow budgeting inside the partner's banking app. Mission: better timing of income to fundamentally change how paycheck-to-paycheck households manage money. $7M+ raised; founders ex-Visa, Salesforce, Upstart; HQ Palo Alto. Work closely with the CTO on real-time card-transaction decisioning (sub-second authorization, dynamic spend limits based on income and cash flow) and integrations with banking + payments partners. Stack: Ruby on Rails + PostgreSQL backend, React frontend, Heroku. Strong full-stack and API design experience required; fintech background a bonus. AI as a force multiplier expected.",
  //     chips: ["Fullstack", "Payments", "React", "Public benefit"],
  //     url: "https://jobs.ashbyhq.com/Reset/b40547a5-3b95-4646-8786-147cf83b4181?utm_source=rb8JwX8KGV",
  //     postedDate: "2026-04-28",
  //   },

  // senior-software-engineer-assurance-omada: Omada - req closed; the only remaining platform role is Python-only Data & AI
  //   "senior-software-engineer-assurance-omada": {
  //     id: "senior-software-engineer-assurance-omada",
  //     title: "Senior Software Engineer, Assurance",
  //     sponsorId: "omada",
  //     location: "Remote (US Only)",
  //     type: "Full-time",
  //     salary: "$179K - $224K",
  //     description:
  //       "Omada Health is hiring a Senior Software Engineer for its Assurance / agentic systems team, powering AI Transformation across Engineering, Product, and Design. Sitting inside Architecture & Infrastructure, the team defines the patterns, tools, and infrastructure that let every engineer, PM, and designer use AI to build, test, and operate software safely, orchestrating agentic software development with quality built in by design. Work at the intersection of infrastructure and application development on Omada's Ruby/Rails stack (PostgreSQL, Kafka). $179.4-224.3K base in CA/NY/WA ($171.6-214.5K in CO) + bonus + equity. US-based.",
  //     chips: ["AI/ML", "Platform", "Kafka", "AI-native"],
  //     url: "https://job-boards.greenhouse.io/omadahealth/jobs/7997294",
  //     postedDate: "2026-06-18",
  //   },

  // senior-software-engineer-member-omada: Omada - req closed; see above
  //   "senior-software-engineer-member-omada": {
  //     id: "senior-software-engineer-member-omada",
  //     title: "Senior Software Engineer (Member Engineering)",
  //     sponsorId: "omada",
  //     location: "Remote (US Only)",
  //     type: "Full-time",
  //     salary: "$179K - $224K",
  //     description:
  //       "Omada Health is hiring a Senior Software Engineer for the Member Engineering team to build the backends powering mobile applications for members and web applications for providers delivering digital healthcare. Spend 80-90% of time hands-on coding, mentor junior engineers, and propose AI solutions to complex problems. 7+ years experience with Ruby or Python, relational databases (PostgreSQL/MySQL), scalable APIs, and CI/CD pipelines. $172-224K base depending on state + bonus + equity. US-based.",
  //     chips: ["Backend", "PostgreSQL", "Polyglot", "Mentorship"],
  //     url: "https://job-boards.greenhouse.io/omadahealth/jobs/7822840",
  //     postedDate: "2026-05-10",
  //   },

  // full-stack-engineer-upmetrics: UpMetrics - Lever board is down to a single Senior Client Manager role
  //   "full-stack-engineer-upmetrics": {
  //     id: "full-stack-engineer-upmetrics",
  //     title: "Full Stack Software Engineer",
  //     companyId: "upmetrics",
  //     companyName: "UpMetrics",
  //     companyLogo: "/company_upmetrics.png",
  //     location: "Remote (US) / San Francisco, CA",
  //     type: "Full-time",
  //     salary: "$145K - $170K",
  //     description:
  //       "UpMetrics is an impact-reporting and analytics platform for nonprofits, foundations, and impact investors. You'll build and evolve the Ruby on Rails API (background jobs, data models) plus rich Vue.js + TypeScript front-end experiences on MySQL; 6+ years wanted. HQ at 300 Brannan St, San Francisco (SOMA).",
  //     chips: ["Fullstack", "Vue", "MySQL"],
  //     url: "https://jobs.lever.co/UpMetrics/62b78791-e881-44c7-bf21-c82bce483081",
  //     postedDate: "2026-06-19",
  //   },

  // senior-fullstack-engineer-jukebox: Jukebox Health - req closed; all 43 open roles are clinical or construction
  //   "senior-fullstack-engineer-jukebox": {
  //     id: "senior-fullstack-engineer-jukebox",
  //     title: "Senior Fullstack Engineer",
  //     companyId: "jukeboxhealth",
  //     companyName: "Jukebox Health",
  //     companyLogo: "/company_jukeboxhealth.svg",
  //     location: "Remote (US)",
  //     type: "Full-time",
  //     salary: "$180K - $210K + equity",
  //     description:
  //       "Jukebox Health makes homes safer for older adults, delivering home-safety modifications through Medicare/Medicaid plans; $30.5M raised (Series A: Valtruis, Home Depot Ventures, Equitage). This senior role builds the platform end to end on a Ruby on Rails backend with a React + TypeScript frontend. NYC HQ, remote across the US.",
  //     chips: ["Fullstack", "React", "TypeScript"],
  //     url: "https://job-boards.greenhouse.io/jukeboxhealth/jobs/4284648009",
  //     postedDate: "2026-07-01",
  //   },

  // software-engineer-product-engagement-thatch: Thatch - posting returns a genuine Job Not Found page
  //   "software-engineer-product-engagement-thatch": {
  //     id: "software-engineer-product-engagement-thatch",
  //     title: "Software Engineer: Full Stack, Product Engagement",
  //     sponsorId: "thatch",
  //     location: "Remote (US) / San Francisco",
  //     type: "Full-time",
  //     salary: "$170K - $200K",
  //     description:
  //       "Thatch is hiring a Full Stack Engineer on the Product Engagement team to enhance how members and employers experience the platform — onboarding, activation, and enrollment flows. Build user-facing features and backend systems while using data and instrumentation to drive engagement. Work across Ruby on Rails, React, and TailwindCSS, collaborating with product and design to ship impactful changes. $170k-$200k.",
  //     chips: ["Product Eng", "Fullstack", "React"],
  //     url: "https://thatch.com/jobs/software-engineer-full-stack-product-engagement-5171664008",
  //     postedDate: "2026-04-27",
  //   },

  // software-engineer-relevant-healthcare: Relevant Healthcare - 404; their Lead Engineer role stays on the board
  //   "software-engineer-relevant-healthcare": {
  //     id: "software-engineer-relevant-healthcare",
  //     title: "Software Engineer",
  //     companyId: "relevanthealthcare",
  //     companyName: "Relevant Healthcare",
  //     companyLogo: "/company_relevanthealthcare.png",
  //     location: "Remote (US)",
  //     type: "Full-time",
  //     salary: "$115K - $165K",
  //     description:
  //       "Relevant Healthcare is a bootstrapped, profitable ~25-person team building an analytics and population-health platform for community health centers. This role works across a Ruby on Rails backend with a TypeScript/React frontend (Apollo/GraphQL, d3, Go, GCP). Fully remote, US/Canada.",
  //     chips: ["Fullstack", "GraphQL", "Profitable"],
  //     url: "https://relevant.healthcare/jobs/software-engineer/",
  //     postedDate: "2026-06-20",
  //   },

  // senior-fullstack-engineer-opendate: Opendate - role gone; only open eng role is a Chicago data-migration specialist
  //   "senior-fullstack-engineer-opendate": {
  //     id: "senior-fullstack-engineer-opendate",
  //     title: "Senior Full-Stack Software Engineer",
  //     companyId: "opendate",
  //     companyName: "Opendate",
  //     companyLogo: "/company_opendate.png",
  //     location: "Remote (US)",
  //     type: "Full-time",
  //     description:
  //       "Opendate is the operating system for live events: booking, ticketing, and settlement for 200+ independent venues, doubled in the past year. $14M Series A led by High Alpha (January 2026). You'll work in a monolithic Ruby on Rails codebase with PostgreSQL, Redis, BigQuery, and React; the team says every engineer has AI teammates in their daily workflow. Remote US, with Indianapolis and Chicago offices to drop into.",
  //     chips: ["Fullstack", "React", "PostgreSQL", "AI-native"],
  //     url: "https://www.opendate.io/careers/senior-full-stack-software-engineer",
  //     postedDate: "2026-07-01",
  //   },

  // senior-fullstack-engineer-checkmate: Checkmate - rubyonrails.org post expired (410), itsacheckmate.com lists no openings
  //   "senior-fullstack-engineer-checkmate": {
  //     id: "senior-fullstack-engineer-checkmate",
  //     title: "Senior Full Stack Engineer",
  //     companyId: "checkmate",
  //     companyName: "Checkmate",
  //     companyLogo: "/company_checkmate.png",
  //     location: "Remote (US)",
  //     type: "Full-time",
  //     salary: "$180K",
  //     description:
  //       "Checkmate powers restaurant ordering: POS integrations, voice AI, and kiosks for enterprise restaurant brands. $21.5M raised, Series B led by Tiger Global. The stack is Ruby on Rails and React with Sidekiq, REST/GraphQL APIs, and PostgreSQL/MySQL, in what the team calls an AI-led SDLC where engineers are expected to leverage AI coding agents daily. 100% remote, US.",
  //     chips: ["Fullstack", "React", "Sidekiq", "AI-native"],
  //     url: "https://jobs.rubyonrails.org/jobs/34523-senior-full-stack-engineer-ruby-on-rails-reactjs-checkmate",
  //     postedDate: "2026-07-01",
  //   },

  /* ---- October 2, 2026 audit ---- */
  // Closed, no qualifying replacement on the same board:
  // senior-software-engineer-authorium: Authorium - Ashby closed; its one remaining eng role replaced software-engineer-authorium in place
  //   url: "https://jobs.ashbyhq.com/Authorium/dc83e0dd-9279-4381-9930-fca2c5f2b4be", postedDate: "2026-06-19"
  // software-engineer-i-handshake-ai: Handshake - Ashby closed; none of the 76 open roles names Ruby or Rails
  //   url: "https://jobs.ashbyhq.com/Handshake/9a93ec72-d396-4971-8d4c-222094f9c5a3", postedDate: "2026-09-07"
  // senior-fullstack-engineer-ai-core-circle: Circle - Ashby closed; the AI Platform lead roles that replaced it are outside the US (CMS role stays)
  //   url: "https://jobs.ashbyhq.com/circle/77d16455-292a-4926-a182-58a9e2950c9c", postedDate: "2026-09-07"
  // software-engineer-platforms-integrations-salma: Salma Health - Ashby closed; board is all clinical roles
  //   url: "https://jobs.ashbyhq.com/salma-health/91df7bfc-b8a0-4ac6-a5f4-e1fc3e896c9d", postedDate: "2026-07-01"
  // senior-fullstack-engineer-arkestro: Arkestro - GH 404; only an SDET role lists Ruby among several languages
  //   url: "https://job-boards.greenhouse.io/arkestroinc/jobs/5161290007", postedDate: "2026-06-20"
  // senior-platform-engineer-pairteam: Pair Team - GH 404; none of the 19 open roles names Ruby or Rails
  //   url: "https://job-boards.greenhouse.io/pairteam/jobs/8642973002", postedDate: "2026-09-04"
  // product-engineer-warehouse-ops-revivn: Revivn - GH 404; the remaining Rails role (Customer Platform) is in-office Brooklyn
  //   url: "https://job-boards.greenhouse.io/revivn/jobs/5212662007", postedDate: "2026-09-07"
  // senior-product-engineer-govly: Govly - Rippling redirects to job_not_found; board has only an SDR role
  //   url: "https://ats.rippling.com/govly-inc/jobs/ec8496c3-b203-46eb-bc78-13d1d0856756", postedDate: "2026-09-07"
  // senior-fullstack-rails-piesystems: Pie Systems - Wellfound 410 ("taken down"); company page lists no jobs
  //   url: "https://wellfound.com/jobs/3076798-sr-fullstack-engineer-ror", postedDate: "2026-06-19"
  // founding-senior-fullstack-duler: Duler - rubyonremote says "This job has expired"; duler.com has no careers page
  //   url: "https://rubyonremote.com/jobs/74860-founding-senior-full-stack-engineer-at-duler", postedDate: "2026-08-07"
  // Closed and replaced in place with the same company's current Rails role:
  //   Authorium Software Engineer (b59ff28c) -> Software Engineer, remote US (6db2443f)
  //   Smartleaf Platform Team (b3cbac93) -> Feature Team (56df975e)
  //   Gusto Principal, Pay Group (GH 7027020) -> Staff SWE, Financial Platform (GH 8205075)
  //   Omada Senior SWE, Core Systems (GH 8051562) -> Senior SWE, Solutions Engineering (GH 8202172)
  //   Reveal Full Stack (Lever 73687bbb) -> re-posted as Lever b84a511d
  //   Order.co Senior SWE (Rippling 1dd35919) -> Senior SWE, Payments (Rippling 6f76c6d1)
  //   Order.co Senior SWE, Payments (Rippling 6f76c6d1) -> Senior SRE (Rippling 16354b9c),
  //     swapped October 23, 2026 at the company's request; the Payments posting was
  //     still open and content-checked that day, so it can come back if they ask.
  //   Quantic Senior SWE (LinkedIn 4463625394, expired) -> Staff SWE (LinkedIn 4465578261)
  //   Healthie (LinkedIn 4429604551, closed) -> same role on Greenhouse (4410573009)
  //   Persona Senior Product Security Engineer (a9d3cd2c): still open but names no Ruby or Rails ->
  //     Software Engineer, Security (06ce6de8, re-opened, Rails a plus)

  /* ---- October 19, 2026 audit ---- */
  // Closed, no qualifying replacement on the same board:
  // senior-software-engineer-online-data-stores-persona: Persona - Ashby closed; the only open eng role (Senior SWE, Edge) is Cloudflare/Istio networking with Ruby as a nice-to-have
  //   url: "https://jobs.ashbyhq.com/persona/4dcc5ffd-2f9c-4f15-8865-a0629fff6b70", postedDate: "2026-09-06"
  // software-engineer-security-persona: Persona - Ashby closed again; see above
  //   url: "https://jobs.ashbyhq.com/persona/06ce6de8-8541-4dfd-9c09-3e467d5f91bb", postedDate: "2026-10-02"
  // product-engineer-patch: Patch - Ashby closed; the one eng opening (Market Intelligence) names no Ruby or Rails
  //   url: "https://jobs.ashbyhq.com/patch.io/8d3edb1a-3846-436c-a286-700a1e923e0f", postedDate: "2026-04-28"
  // staff-product-engineer-1-stepful: Stepful - Ashby closed; no product engineering roles left (only NYC EM, Data, no Ruby)
  //   url: "https://jobs.ashbyhq.com/stepful/10cb2e4c-acb5-43d2-b3ae-56fa296a1125", postedDate: "2026-06-19"
  // senior-product-engineer-1-stepful: Stepful - Ashby closed; see above
  //   url: "https://jobs.ashbyhq.com/stepful/06376db3-9192-4ff4-bcbc-6635a878ed81", postedDate: "2026-06-19"
  // head-of-engineering-perfect-venue: Perfect Venue - Ashby closed; the one eng opening (Forward Deployed Engineer) names no Ruby or Rails
  //   url: "https://jobs.ashbyhq.com/perfect-venue/087a3656-2951-44a1-8f7e-76fa081b0676", postedDate: "2026-09-07"
  // senior-software-engineer-edfinity: Edfinity - rubyonrails.org post HTTP 410; no careers page or other listing found
  //   url: "https://jobs.rubyonrails.org/jobs/39438-senior-software-engineer-remote-edfinity", postedDate: "2026-09-06"
  // jr-ruby-on-rails-developer-amphenol: Amphenol Borisch - LinkedIn redirects to expired_jd_redirect; no other Rails listing found
  //   url: "https://www.linkedin.com/jobs/view/4453291666", postedDate: "2026-09-07"
  // Closed and replaced in place with the same company's current Rails role:
  //   Chime Support Foundations (GH 8607195002) -> Software Engineer, Trust & Safety (GH 8875663002)
  //   GitHub Senior SWE, Client Apps Platform (5756) -> Staff SWE, Issues and Projects (5580)
  //   General Medicine Full-Stack Engineer (Ashby bf71b5f5) -> Full-Stack Engineer (SF) (Ashby 58b11e7a)
  //   Circle Senior Full-Stack Engineer, CMS (Ashby bf99b611) -> Lead Engineer, AI Platform (Ashby cb085d54)

};

// Helper functions
export function getJob(jobId) {
  return jobs[jobId];
}

// A listing's company identity. Most listings carry only a sponsorId or a
// startupId and take their name from that record, so `companyName` alone
// misses more than half the board. /jobs and the homepage networking count
// both resolve it here so the two can never disagree about how many companies
// are hiring. Returns null when a listing carries no reference at all, which
// callers filter out rather than counting as a phantom company.
export function jobCompanyId(job) {
  return job.sponsorId || job.startupId || job.companyId || null;
}

// The company name a listing shows, resolved the way /jobs resolves it: the
// sponsor or startup record wins over an inline companyName.
export function jobCompanyName(job) {
  if (job.sponsorId) return getSponsor(job.sponsorId)?.name || job.sponsorId;
  if (job.startupId) return getStartup(job.startupId)?.name || job.startupId;
  return job.companyName;
}

export function getAllJobs() {
  return Object.values(jobs);
}

export function getJobsBySponsor(sponsorId) {
  return Object.values(jobs).filter((job) => job.sponsorId === sponsorId);
}

export function getJobsByStartup(startupId) {
  return Object.values(jobs).filter((job) => job.startupId === startupId);
}

export function getSortedJobs() {
  // Sort by posted date (newest first)
  return Object.values(jobs).sort((a, b) => {
    return new Date(b.postedDate) - new Date(a.postedDate);
  });
}
