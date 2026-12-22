export const events = {
  "sfruby-conf-2025": {
    id: "sfruby-conf-2025",
    name: "San Francisco Ruby Conference 2025",
    type: "conference",
    date: "2025-11-19",
  },
  "sfruby-meetup-jan-2026": {
    id: "sfruby-meetup-jan-2026",
    name: "SF Ruby Meetup, January @ Persona",
    type: "meetup",
    date: "2026-01-22",
  },
};

export const GCS_PHOTO_BASE = "https://storage.googleapis.com/sfruby-photo-gallery";

export const photoAlbums = {
  "conf2025-film1": {
    id: "conf2025-film1",
    eventId: "sfruby-conf-2025",
    title: "Conference Film Roll 1",
    description: "Film photography from SF Ruby Conference 2025",
    featured: true,
    author: "Bruno Bornsztein",
    photos: ["film1_01.jpg", "film1_03.jpg"],
  },
  "meetup-jan-2026": {
    id: "meetup-jan-2026",
    eventId: "sfruby-meetup-jan-2026",
    title: "January at Persona",
    description: "Photos from the January meetup",
    featured: false,
    photos: ["jan_01.jpg"],
  },
};
