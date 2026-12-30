www_host = ->(request) { request.host == "www.#{AppConfig.canonical_host}" }
constraints(www_host) do
  match "(*path)", via: :all, format: false, to: redirect { |_params, request| AppConfig.canonical_url(request.original_fullpath) }
end

requested_path_with_trailing_slash = ->(request) { request.original_fullpath.split("?", 2).first.then { it.end_with?("/") && it != "/" } }
get "*path", constraints: requested_path_with_trailing_slash, format: false, to: redirect { |_params, request|
  requested_path, query = request.original_fullpath.split("?", 2)
  [requested_path.squeeze("/").chomp("/"), query].compact.join("?")
}

get "conference-2025", to: redirect("/schedule-2025")
get "2025", to: redirect("/schedule-2025"), as: nil
get "schedule-2026", to: redirect("/2026#schedule"), as: nil
get "conference-2026", to: redirect("/2026"), as: nil
get "og/conference.png", to: redirect("/og/conference-2026.png"), format: false, as: nil
get "og/sponsor.png", to: redirect("/og/sponsor-2026.png"), format: false, as: nil
get "register", to: redirect(CommunityConfig.luma_url)
get "slack", to: redirect(CommunityConfig.slack_url, status: 302)
get "talks(/*rest)", to: redirect("/videos"), format: false
get "startup-demos", to: redirect("/startups")
get "news/:issue", to: redirect("/", status: 302), constraints: {issue: /2026-[^\/]*/}
get "schedule", to: redirect("/2026#schedule", status: 302)
get "speakers", to: redirect("/speakers-2026", status: 302)
get "sponsors", to: redirect("/sponsor-2027", status: 302)
get "meetup-2026-06", to: redirect("/meetup"), as: nil
get "lunch", to: redirect("/2026"), as: nil
get "dining", to: redirect("/schedule-2025"), as: nil
get "wifi", to: redirect("/schedule-2025"), as: nil
get "team", to: redirect("/", status: 302), as: nil
get "manager", to: redirect("/", status: 302), as: nil
