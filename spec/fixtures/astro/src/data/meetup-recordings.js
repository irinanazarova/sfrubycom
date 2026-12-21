const recordings = [
  { id: "meetup-2026-02", title: "SF Bay Area Ruby Meetup - February 2026", date: "2026-02-26", youtubeId: "9-PWz9nbrT8", venue: "Sentry", talks: [
    { title: "Error budgets", speaker: "Grace Hopper", company: "Sentry, Inc.", timestamp: 60 },
    { title: "Announcements", speaker: "Ada Lovelace & Alan Turing", timestamp: 900 },
    { title: "Lightning round", speaker: "Grace Hopper", timestamp: 0, openMic: true },
  ] },
  { id: "meetup-2024-07", date: "2024-07-18", venue: "Nowhere HQ", talks: [{ title: "Lost talk", speaker: "Nobody" }] },
];

export function getAllMeetupRecordings() {
  return recordings;
}
