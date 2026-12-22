const RADIANS = Math.PI / 180
const MS_PER_DAY = 86_400_000
const J2000_UNIX_DAYS = 10_957.5
const NEW_MOON_UNIX_DAYS = 10_962.6
const LUNAR_MONTH_DAYS = 29.530588853
const EARTH_TILT_DEGREES = 23.439
const SAN_FRANCISCO = { latitude: 37.7749, longitude: -122.4194 }

const sin = (degrees) => Math.sin(degrees * RADIANS)
const cos = (degrees) => Math.cos(degrees * RADIANS)
const atan2 = (y, x) => Math.atan2(y, x) / RADIANS
const cycle = (value, length) => ((value % length) + length) % length

function positionOnEcliptic(unixMs, degreesAheadOfSun) {
  const days = unixMs / MS_PER_DAY - J2000_UNIX_DAYS
  const anomaly = 357.529 + 0.98560028 * days
  const sunLongitude = 280.459 + 0.98564736 * days + 1.915 * sin(anomaly) + 0.02 * sin(2 * anomaly)
  const longitude = sunLongitude + degreesAheadOfSun
  const rightAscension = atan2(cos(EARTH_TILT_DEGREES) * sin(longitude), cos(longitude))
  const declination = Math.asin(sin(EARTH_TILT_DEGREES) * sin(longitude)) / RADIANS
  const siderealDegrees = 280.46062 + 360.98564737 * days + SAN_FRANCISCO.longitude
  const hourAngle = siderealDegrees - rightAscension
  const { latitude } = SAN_FRANCISCO

  const altitude = Math.asin(sin(latitude) * sin(declination) + cos(latitude) * cos(declination) * cos(hourAngle)) / RADIANS
  const azimuth = cycle(180 + atan2(sin(hourAngle), cos(hourAngle) * sin(latitude) - (sin(declination) / cos(declination)) * cos(latitude)), 360)
  return { altitude, azimuth }
}

export const moonPhase = (unixMs) => cycle((unixMs / MS_PER_DAY - NEW_MOON_UNIX_DAYS) / LUNAR_MONTH_DAYS, 1)

export const sunPosition = (unixMs) => positionOnEcliptic(unixMs, 0)

export const moonPosition = (unixMs) => positionOnEcliptic(unixMs, moonPhase(unixMs) * 360)
