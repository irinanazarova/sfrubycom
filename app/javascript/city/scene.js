import { moonPhase, moonPosition, sunPosition } from "city/sky"
import { buildingAt, layOutSkyline, LOBBY_HEIGHT, seededRandom } from "city/skyline"

export const SMALLEST_PIXEL_CSS_PX = 3
const COMPOSED_FOR = { width: 480, height: 215 }

const PROMENADE_HEIGHT = 25
const BAY_HEIGHT = 17
const HOUSE_BASE_ABOVE_SHORE = 20
const TOWER_BASE_ABOVE_SHORE = 36
const HILLS_ABOVE_SHORE = 48
const CITY_ENDS_AT = 0.72
const SUTRO_AT = 0.53
const BRIDGE = { from: 0.7, to: 0.99, towers: [0.27, 0.76], deckAboveShore: 32, topAboveShore: 72 }
const EASTERNMOST_AZIMUTH = 60
const VISIBLE_AZIMUTHS = 240
const PIXELS_PER_DEGREE_OF_ALTITUDE = 1.75

const hex = (color) => [1, 3, 5].map((start) => parseInt(color.slice(start, start + 2), 16))
const mix = (from, to, ratio) => from.map((channel, index) => channel + (to[index] - channel) * ratio)
const css = (color) => `rgb(${color.map(Math.round).join(" ")})`
const clamp = (value, min, max) => Math.min(Math.max(value, min), max)

const SKIES = [
  [-16, "#04123a", "#071f56", "#022571", "#123a57"],
  [-7, "#071f56", "#002d95", "#8f1610", "#b14416"],
  [-1, "#022571", "#b52e27", "#da5513", "#f4c700"],
  [6, "#236a97", "#62bbee", "#ffcdc6", "#fcd21f"],
  [18, "#2b86bd", "#3ea3dd", "#62bbee", "#c3e5f9"]
].map(([altitude, ...colors]) => ({ altitude, colors: colors.map(hex) }))
const SKY_BANDS = 14
const DITHER = [0, 8, 2, 10, 12, 4, 14, 6, 3, 11, 1, 9, 15, 7, 13, 5].map((step) => (step + 0.5) / 16)
const ditherAt = (x, y) => DITHER[(y % 4) * 4 + (x % 4)]

const BY_DAY_AND_NIGHT = {
  hills: ["#8aa6c4", "#0a2740"],
  city: ["#4b8b5a", "#071f3a"],
  embankment: ["#3f7a4c", "#06182e"],
  bridge: ["#e03427", "#8f1610"],
  sutro: ["#b52e27", "#5c0c08"],
  outline: ["#1d3a57", "#020817"],
  tower: ["#c3d3e4", "#0a2740"],
  towerShade: ["#93acc6", "#071a30"],
  roof: ["#b52e27", "#4a0006"],
  water: ["#2b86bd", "#04123a"],
  wave: ["#93d2f4", "#1d5378"],
  grass: ["#46b957", "#1d5a3a"],
  stone: ["#7c8da1", "#1f2f4a"],
  joint: ["#678098", "#14213a"],
  fog: ["#ffffff", "#466496"]
}
const HOUSE_WALLS = [["#ffcdc6", "#22315e"], ["#fff3bf", "#1b2b55"], ["#c3e5f9", "#152850"], ["#ffffff", "#1d3160"]]
const WINDOW = { byDay: "#2b6aa0", lit: "#fcd21f", entryLevel: "#46e05f" }
const CHOSEN_WALL = "#ff5545"
const BEACON = "#ff5545"

function skyColors(altitude) {
  const above = SKIES.findIndex((sky) => sky.altitude > altitude)
  if (above === 0) return SKIES[0].colors
  if (above === -1) return SKIES.at(-1).colors
  const [from, to] = [SKIES[above - 1], SKIES[above]]
  const ratio = (altitude - from.altitude) / (to.altitude - from.altitude)
  return from.colors.map((color, index) => mix(color, to.colors[index], ratio))
}

export class Scene {
  constructor(canvas, companies) {
    this.canvas = canvas
    this.context = canvas.getContext("2d")
    this.companies = companies
    this.frame = 0
  }

  resize(cssWidth, cssHeight) {
    this.pixelCssPx = Math.max(Math.floor(Math.min(cssWidth / COMPOSED_FOR.width, cssHeight / COMPOSED_FOR.height)), SMALLEST_PIXEL_CSS_PX)
    this.width = this.canvas.width = Math.ceil(cssWidth / this.pixelCssPx)
    this.height = this.canvas.height = Math.ceil(cssHeight / this.pixelCssPx)
    this.shore = this.height - PROMENADE_HEIGHT
    this.sky = null
    this.buildings = layOutSkyline(this.companies, this.width, {
      towerBase: this.shore - TOWER_BASE_ABOVE_SHORE, houseBase: this.shore - HOUSE_BASE_ABOVE_SHORE
    })
  }

  get zoom() {
    return this.pixelCssPx / SMALLEST_PIXEL_CSS_PX
  }

  buildingAt(cssX, cssY) {
    return buildingAt(this.buildings, cssX / this.pixelCssPx, cssY / this.pixelCssPx)
  }

  get downtownCssX() {
    const pyramid = this.buildings.find((building) => building.pyramid)
    return pyramid ? (pyramid.x + pyramid.width / 2) * this.pixelCssPx : 0
  }

  draw(unixMs, chosen) {
    if (!this.width || !this.height) return

    const sun = sunPosition(unixMs)
    this.daylight = clamp((sun.altitude + 8) / 16, 0, 1)
    this.colors = Object.fromEntries(Object.entries(BY_DAY_AND_NIGHT).map(([name, pair]) => [name, this.byDaylight(pair)]))

    this.drawSky(sun.altitude)
    this.drawStars()
    this.drawMoon(unixMs, sun)
    if (sun.altitude > -4) this.drawDisc(sun.altitude > 8 ? "#fff3bf" : "#fcd21f", this.pointInSky(sun), 8)
    this.drawHills()
    this.drawSutroTower()
    this.drawCityGround()
    this.drawBridge()
    for (const building of this.buildings) this.drawBuilding(building, building.company_slug === chosen?.company_slug)
    this.drawBay()
    this.drawFog()
    this.drawPromenade()
  }

  get isDark() {
    return this.daylight < 0.65
  }

  byDaylight([day, night]) {
    return css(mix(hex(night), hex(day), this.daylight))
  }

  fill(color, x, y, width, height) {
    this.context.fillStyle = color
    this.context.fillRect(Math.round(x), Math.round(y), Math.round(width), Math.round(height))
  }

  pointInSky({ altitude, azimuth }) {
    return {
      x: ((azimuth - EASTERNMOST_AZIMUTH) / VISIBLE_AZIMUTHS) * this.width,
      y: this.shore - HILLS_ABOVE_SHORE - altitude * PIXELS_PER_DEGREE_OF_ALTITUDE
    }
  }

  drawSky(altitude) {
    if (!this.sky || Math.abs(altitude - this.skyAltitude) > 0.3) this.paintSky(altitude)
    this.context.putImageData(this.sky, 0, 0)
  }

  paintSky(altitude) {
    const stops = skyColors(altitude)
    const palette = Array.from({ length: SKY_BANDS + 1 }, (_, band) => {
      const position = (band / SKY_BANDS) * (stops.length - 1)
      const stop = Math.min(Math.floor(position), stops.length - 2)
      return mix(stops[stop], stops[stop + 1], position - stop)
    })
    this.sky = new ImageData(this.width, this.height)
    this.skyAltitude = altitude
    for (let y = 0; y < this.height; y++) {
      const position = Math.min(y / (this.shore - BAY_HEIGHT), 0.999) * SKY_BANDS
      const band = Math.floor(position)
      for (let x = 0; x < this.width; x++) {
        const color = palette[position - band > ditherAt(x, y) ? band + 1 : band]
        this.sky.data.set([...color, 255], (y * this.width + x) * 4)
      }
    }
  }

  drawStars() {
    if (this.daylight > 0.6) return
    const random = seededRandom(9)
    const count = this.width / 5
    for (let star = 0; star < count; star++) {
      const [x, y, brightness] = [random() * this.width, random() * (this.shore - TOWER_BASE_ABOVE_SHORE), 0.4 + random() * 0.6]
      const blinking = (this.frame + star * 7) % 50 < 4
      this.context.globalAlpha = blinking ? 0.2 : (1 - this.daylight) * brightness
      this.fill("#ffffff", x, y, 1, 1)
    }
    this.context.globalAlpha = 1
  }

  drawMoon(unixMs, sun) {
    const moon = moonPosition(unixMs)
    if (moon.altitude < -4 || sun.altitude > 2) return
    const radius = 7
    const phase = moonPhase(unixMs)
    const shadowEdge = Math.cos(phase * 2 * Math.PI)
    const center = this.pointInSky(moon)
    this.drawDisc("#1d3a78", center, radius)
    this.drawDisc("#ffffff", center, radius, (dx, dy) => {
      const edge = shadowEdge * Math.sqrt(Math.max(radius ** 2 - dy ** 2, 0))
      return phase < 0.5 ? dx >= edge : dx <= -edge
    })
  }

  drawDisc(color, { x, y }, radius, includes = () => true) {
    for (let dy = -radius; dy <= radius; dy++) {
      for (let dx = -radius; dx <= radius; dx++) {
        if (dx ** 2 + dy ** 2 <= radius ** 2 + 1 && includes(dx, dy)) this.fill(color, x + dx, y + dy, 1, 1)
      }
    }
  }

  drawHills() {
    const horizon = this.shore - HILLS_ABOVE_SHORE
    const hill = (at, center, breadth, height) => height * Math.exp(-(((at - center) / breadth) ** 2))
    for (let x = 0; x < this.width; x++) {
      const at = x / this.width
      this.fill(this.colors.hills, x, horizon - hill(at, SUTRO_AT, 0.13, 18) - hill(at, 0.93, 0.11, 13) - 3 * Math.sin(at * 21), 1, HILLS_ABOVE_SHORE + 20)
    }
  }

  drawSutroTower() {
    const x = Math.round(this.width * SUTRO_AT)
    const foot = this.shore - HILLS_ABOVE_SHORE - 14
    for (const mast of [-4, 0, 4]) this.fill(this.colors.sutro, x + mast, foot - 32, 1, 36)
    for (const bar of [-14, -24]) this.fill(this.colors.sutro, x - 4, foot + bar, 9, 1)
    if (this.isDark && this.frame % 20 < 10) this.fill(BEACON, x, foot - 33, 1, 1)
  }

  drawCityGround() {
    const end = this.width * CITY_ENDS_AT
    for (let x = 0; x < end + 14; x++) {
      this.fill(this.colors.city, x, this.shore - TOWER_BASE_ABOVE_SHORE - 3 + Math.sin(x / 17) * 2 + Math.max(x - end, 0) * 2.5, 1, 60)
    }
    this.fill(this.colors.embankment, 0, this.shore - HOUSE_BASE_ABOVE_SHORE, end, 4)
  }

  drawBridge() {
    const left = this.width * BRIDGE.from
    const right = this.width * BRIDGE.to
    const [first, second] = BRIDGE.towers.map((at) => left + (right - left) * at)
    const deck = this.shore - BRIDGE.deckAboveShore
    const top = this.shore - BRIDGE.topAboveShore
    const red = this.colors.bridge
    const sag = (ratio) => top + (deck - 4 - top) * ratio

    for (const tower of [first, second]) {
      for (const leg of [-3, 2]) this.fill(red, tower + leg, top, 2, this.shore - BAY_HEIGHT + 3 - top)
      for (const bar of [2, 11, 20, 29]) this.fill(red, tower - 3, top + bar, 7, 2)
    }
    for (let x = Math.round(left); x < right; x++) {
      let cable = sag(1 - (((x - first) / (second - first)) * 2 - 1) ** 2)
      if (x < first) cable = sag(((first - x) / (first - left)) ** 1.25)
      if (x > second) cable = sag(((x - second) / (right - second)) ** 1.25)
      this.fill(red, x, cable, 1, 1)
      if (x % 4 === 0) {
        this.context.globalAlpha = 0.65
        this.fill(red, x, cable, 1, deck - cable)
        this.context.globalAlpha = 1
      }
    }
    this.fill(red, left - 10, deck, this.width, 2)
  }

  drawBuilding(building, chosen) {
    if (building.pyramid) return this.drawPyramid(building, chosen)

    const { x, width, base, height, house } = building
    const top = base - height
    const wall = chosen ? CHOSEN_WALL : house ? this.byDaylight(HOUSE_WALLS[building.number % HOUSE_WALLS.length]) : this.colors.tower
    this.fill(this.colors.outline, x - 1, top - 1, width + 2, height + 1)
    this.fill(wall, x, top, width, height)
    if (house) {
      this.fill(this.colors.roof, x - 1, top - 1, width + 2, 2)
      this.fill(this.colors.roof, x + 1, top - 3, width - 2, 2)
    } else {
      this.fill(this.colors.towerShade, x + width - 2, top, 2, height)
    }
    this.drawWindows(building, (window) => ({ x: x + 1, y: top + 3 + window * building.storey, width: width - (house ? 2 : 3) }))
  }

  drawPyramid(building, chosen) {
    const { x, width, base, height, storey, roles_count: roles } = building
    const middle = x + width / 2
    const halfWidthAt = (y) => Math.max(((width / 2) * (height - (base - y))) / height, 0.5)
    for (let y = base - height; y < base; y++) {
      const half = halfWidthAt(y)
      this.fill(this.colors.outline, middle - half - 1, y, half * 2 + 2, 1)
      this.fill(chosen ? CHOSEN_WALL : this.colors.tower, middle - half, y, half * 2, 1)
      if (half > 2) this.fill(this.colors.towerShade, middle + half - 2, y, 2, 1)
    }
    this.drawWindows(building, (window) => {
      const y = base - LOBBY_HEIGHT - (roles - window) * storey
      const half = halfWidthAt(y)
      return { x: middle - half + 1, y, width: Math.max(half * 2 - 3, 1) }
    })
  }

  drawWindows({ roles_count: roles, entry_level_roles_count: entryLevelRoles, storey }, place) {
    for (let window = 0; window < roles; window++) {
      const { x, y, width } = place(window)
      const color = window < entryLevelRoles ? WINDOW.entryLevel : this.isDark ? WINDOW.lit : WINDOW.byDay
      this.fill(color, x, y, width, storey > 3 ? 3 : storey - 1)
    }
  }

  drawBay() {
    this.fill(this.colors.water, 0, this.shore - BAY_HEIGHT, this.width, BAY_HEIGHT)
    const random = seededRandom(5)
    for (let wave = 0; wave < this.width / 3; wave++) {
      const x = (random() * this.width + this.frame * 0.12 * (1 + (wave % 3))) % this.width
      const y = this.shore - BAY_HEIGHT + 2 + random() * (BAY_HEIGHT - 4)
      const reflectsTheCity = this.isDark && wave % 6 === 0 && x < this.width * CITY_ENDS_AT
      this.fill(reflectsTheCity ? WINDOW.lit : this.colors.wave, x, y, 2 + (wave % 4), 1)
    }
  }

  drawFog() {
    const from = Math.round(this.width * 0.62)
    const middle = this.shore - 22
    for (let y = middle - 18; y < middle + 14; y++) {
      for (let x = from; x < this.width; x++) {
        const drift = x + this.frame * 0.15
        const density = 0.5 + 0.28 * Math.sin(drift / 19 + y / 9) + 0.22 * Math.sin(drift / 7 - y / 5)
        const thinning = (1 - Math.abs(y - middle) / 18) * Math.min((x - from) / (this.width * 0.15), 1)
        if (density * thinning > 0.28 + ditherAt(x, y) * 0.6) this.fill(this.colors.fog, x, y, 1, 1)
      }
    }
  }

  drawPromenade() {
    this.fill("#000000", 0, this.shore, this.width, 1)
    this.fill(this.colors.stone, 0, this.shore + 8, this.width, PROMENADE_HEIGHT)
    this.fill(this.colors.grass, 0, this.shore + 1, this.width, 7)
    for (let x = 0; x < this.width; x += 4) this.fill(this.colors.grass, x, this.shore + 8, 2, 1 + ((x * 7) % 3))
    for (let y = this.shore + 14; y < this.height; y += 8) this.fill(this.colors.joint, 0, y, this.width, 1)
  }
}
