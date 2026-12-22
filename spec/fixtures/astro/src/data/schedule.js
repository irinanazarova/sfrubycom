export const scheduleSlots = {
  REG1: { id: "REG1", day: 1, startTime: "8:00", endTime: "8:50", track: "main", type: "logistics" },
  K1: { id: "K1", day: 1, startTime: "9:00", endTime: "9:30", track: "main", type: "keynote" },
  M1: { id: "M1", day: 1, startTime: "9:40", endTime: "10:10", track: "main", type: "talk" },
  S1: { id: "S1", day: 1, startTime: "9:40", endTime: "10:10", track: "blackbox", type: "demo" },
  LUNCH1: { id: "LUNCH1", day: 1, startTime: "11:40", endTime: "13:20", track: "main", type: "break" },
  PARTY1: { id: "PARTY1", day: 1, startTime: "18:00", endTime: "21:00", track: "main", type: "social" },
};

export const slotAssignments = {
  REG1: "registration",
  M1: "fast-rails",
  S1: "unicorn_co-demo",
  LUNCH1: "lunch",
  PARTY1: "afterparty",
};
