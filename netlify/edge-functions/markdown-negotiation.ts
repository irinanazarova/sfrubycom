import type { Context, Config } from "@netlify/edge-functions";
import { TWINS } from "../../src/lib/markdown-twins.js";

// How agents find and get the Markdown twin of a page. The site stays fully
// static; this only shapes responses at the edge. Checked by the Agent
// Visibility Check (agent-visibility-check.netlify.app):
//
// - HTML URL, Accept prefers text/markdown: the twin, with `Vary: Accept` and a
//   canonical Link header back to the page.
// - HTML URL, anything else: the page, with `Vary: Accept` and a Link header
//   pointing at the twin (some agents read headers and never parse the HTML).
// - /<slug>.md: the twin, with the canonical Link header.
// - /<page>/index.md: the same twin. Netlify serves /jobs as /jobs/, and agents
//   append index.md to a URL that ends in a slash.

// The routes with a twin come from the same list the site builds from, so a
// new twin needs no change here.
type Route = { html: string; md: string };
const routes: Route[] = TWINS.map((t) => ({
  html: t.path === "/" ? "/" : `${t.path}/`,
  md: `/${t.slug}.md`,
}));

const BY_HTML = new Map<string, Route>();
const BY_MD = new Map<string, Route>();
for (const r of routes) {
  BY_HTML.set(r.html, r);
  BY_HTML.set(r.html.replace(/\/$/, "") || "/", r);
  BY_MD.set(r.md, r);
  if (r.html !== "/") BY_MD.set(`${r.html}index.md`, r);
}

// q-value of the most specific Accept entry that matches `type`, or 0.
function quality(entries: { type: string; q: number }[], type: string): number {
  const [major] = type.split("/");
  const exact = entries.find((e) => e.type === type);
  if (exact) return exact.q;
  const group = entries.find((e) => e.type === `${major}/*`);
  if (group) return group.q;
  const any = entries.find((e) => e.type === "*/*");
  return any ? any.q : 0;
}

function parseAccept(header: string) {
  return header
    .split(",")
    .map((part) => {
      const [type, ...params] = part.trim().toLowerCase().split(";");
      const q = params.map((p) => p.trim()).find((p) => p.startsWith("q="));
      const value = q ? Number(q.slice(2)) : 1;
      return { type: type.trim(), q: Number.isFinite(value) ? value : 0 };
    })
    .filter((e) => e.type);
}

// Markdown only when the client names text/markdown and rates it at least as
// high as HTML. A browser's */* never selects it; `text/html,
// text/markdown;q=0.5` gets HTML.
function prefersMarkdown(accept: string): boolean {
  const entries = parseAccept(accept);
  const md = entries.find((e) => e.type === "text/markdown")?.q ?? 0;
  if (md <= 0) return false;
  return md >= quality(entries, "text/html");
}

function markdownResponse(body: BodyInit | null, origin: string, route: Route, negotiated: boolean) {
  const headers = new Headers({
    "Content-Type": "text/markdown; charset=utf-8",
    Link: `<${origin}${route.html}>; rel="canonical"`,
    "Cache-Control": "public, max-age=3600",
  });
  // Caches must key on Accept so HTML and Markdown at one URL don't get crossed.
  if (negotiated) headers.set("Vary", "Accept");
  return new Response(body, { status: 200, headers });
}

export default async (request: Request, context: Context) => {
  const url = new URL(request.url);

  const mdRoute = BY_MD.get(url.pathname);
  if (mdRoute) {
    if (url.pathname === mdRoute.md) {
      // The static file: keep Netlify's headers and add the canonical link.
      const res = await context.next();
      if (!res.ok) return res;
      const out = new Response(res.body, res);
      out.headers.set("Content-Type", "text/markdown; charset=utf-8");
      out.headers.set("Link", `<${url.origin}${mdRoute.html}>; rel="canonical"`);
      return out;
    }
    // The /index.md alias. fetch() has already decoded the body, so its
    // headers (Content-Encoding among them) are not reused. The fetch comes
    // back through here on the .md path, which serves the file.
    const res = await fetch(new URL(mdRoute.md, url.origin));
    if (!res.ok) return;
    return markdownResponse(res.body, url.origin, mdRoute, false);
  }

  const route = BY_HTML.get(url.pathname);
  if (!route) return;

  if (prefersMarkdown(request.headers.get("accept") || "")) {
    const res = await fetch(new URL(route.md, url.origin));
    if (res.ok) return markdownResponse(res.body, url.origin, route, true);
  }

  const res = await context.next();
  const out = new Response(res.body, res);
  out.headers.append("Vary", "Accept");
  out.headers.append("Link", `<${url.origin}${route.md}>; rel="alternate"; type="text/markdown"`);
  return out;
};

export const config: Config = {
  path: [...BY_HTML.keys(), ...BY_MD.keys()],
};
