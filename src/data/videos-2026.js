// Talk videos from the 2026 conference, published on the Evil Martians channel
// (https://www.youtube.com/@evil.martians/videos). Day 1 went up on Dec 1, 2026,
// Day 2 on Dec 2.
//
// Keyed by speakerKey (src/utils/cfpTalks.js), the key every 2026 surface
// shares. Only what YouTube has lives here: the video id and its length in
// seconds. The title, speaker, org and abstract come from buildProfiles(),
// where the CFP app owns the title, so a video can never be named differently
// from the talk on the schedule.
//
// Rendered by the homepage recap, /2026 (the schedule's slots and speaker
// cards), /videos and the Markdown twins. Listed in stage order.
export const talkVideos2026 = {
    "irina-nazarova": { youtubeId: "lsYyTPKoHEM", seconds: 2231 },
    "vladimir-dementyev": { youtubeId: "vZxMkzulpXg", seconds: 2369 },
    "madison-sites": { youtubeId: "ReLofPq5c08", seconds: 2086 },
    "jp-camara": { youtubeId: "kOzesj7HTv4", seconds: 1504 },
    "travis-turner": { youtubeId: "VPd_YY-J14s", seconds: 1862 },
    "svyatoslav-kryukov": { youtubeId: "vfq9HBJnBTI", seconds: 1089 },
    "carmine-paolino": { youtubeId: "bMpNgXovtug", seconds: 1471 },
    "cj-avilla": { youtubeId: "CVGV2U55ypY", seconds: 1563 },
    "sergey-karayev": { youtubeId: "_fFr6rOCyqE", seconds: 1582 },
    "ryan-sherlock": { youtubeId: "1fE5jYEPPCI", seconds: 2330 },
    // Day 2
    "rosa-gutierrez": { youtubeId: "7O0rBvLiFbc", seconds: 1500 },
    "celina-lopez": { youtubeId: "CR_nDR4PF2c", seconds: 1561 },
    "jason-bosco": { youtubeId: "mUDgxuiFsMA", seconds: 2205 },
    "marco-roth": { youtubeId: "vzQLXyNSVlw", seconds: 1865 },
    "alex-coomans": { youtubeId: "Vt0qFBcNpLE", seconds: 1738 },
    "phillip-campbell": { youtubeId: "7uMfhdAgxuk", seconds: 1866 },
    "peter-zhu": { youtubeId: "0J15n70WU2c", seconds: 1661 },
    "cole-robertson": { youtubeId: "DvgrdNcTbAI", seconds: 1694 },
    "jason-thomas": { youtubeId: "69R4AtgBozg", seconds: 1562 },
    "chris-oliver": { youtubeId: "ibwWFgdNAZ0", seconds: 2271 },
};

// The welcome words on each day are not talks and have no speaker profile.
export const openingVideos2026 = [
    {
        day: 1,
        date: "2026-11-10",
        title: "Opening words",
        speaker: "Amanda Kinney",
        org: "Evil Martians",
        youtubeId: "TCefxIUTDvA",
        seconds: 244,
    },
    // Recorded for the opening keynote and played inside it at 0:49; cut out
    // and published on its own on Dec 16, 2026.
    {
        day: 1,
        date: "2026-11-10",
        title: "Opening address",
        speaker: "Garry Tan",
        org: "Y Combinator",
        youtubeId: "IC0vY5NACpM",
        seconds: 107,
    },
];

export const videoFor2026 = (key) => talkVideos2026[key] ?? null;

// "39 min" for a card.
export const minutes = (seconds) => `${Math.round(seconds / 60)} min`;

// The on-site player: /videos plays the video in place and keeps the list.
export const watchHref = (youtubeId) => `/videos?v=${youtubeId}`;
