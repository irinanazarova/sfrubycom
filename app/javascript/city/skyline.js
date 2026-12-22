const TOWER_ROLES_MIN = 2
const WIDE_TOWER_ROLES_MIN = 5
const TALLEST_FACADE_HEIGHT = 62
const LOBBY_HEIGHT = 14
const STOREY = { min: 2, max: 5 }
const PYRAMID = { width: 27, spire: 12 }
const DOWNTOWN = 0.17
const UPTOWN_EVERY = 5
const TOWERS = { from: 0.06, to: 0.68 }
const HOUSES = { from: 0.01, to: 0.7, width: 5, height: 13 }
const unevenTowerTop = (index) => (index * 11) % 13
const unevenHouseTop = (index) => (index * 5) % 4

export function seededRandom(seed) {
  let state = seed
  return () => {
    state = (state * 16_807) % 2_147_483_647
    return state / 2_147_483_647
  }
}

function spread(buildings, widthOf, { from, to }, sceneWidth) {
  const totalWidth = buildings.reduce((sum, building) => sum + widthOf(building), 0)
  const gap = ((to - from) * sceneWidth - totalWidth) / buildings.length
  let x = from * sceneWidth
  return buildings.map((building) => {
    const width = widthOf(building)
    const placed = { ...building, x: Math.round(x), width }
    x += width + gap
    return placed
  })
}

function aroundDowntown(towers) {
  const random = seededRandom(41)
  return towers
    .map((tower, rank) => {
      const distance = rank / towers.length
      const side = rank % UPTOWN_EVERY === 1 ? -DOWNTOWN : 1 - DOWNTOWN
      return { tower, address: DOWNTOWN + side * distance + Math.min(distance * 2, 0.2) * (random() - 0.5) }
    })
    .sort((a, b) => a.address - b.address)
    .map(({ tower }) => tower)
}

function towerWidth({ pyramid, roles_count: roles }) {
  if (pyramid) return PYRAMID.width
  return roles >= WIDE_TOWER_ROLES_MIN ? 10 : 6
}

function raiseTower(tower, index) {
  const storey = Math.min(Math.max(Math.floor((TALLEST_FACADE_HEIGHT - LOBBY_HEIGHT) / tower.roles_count), STOREY.min), STOREY.max)
  const height = LOBBY_HEIGHT + tower.roles_count * storey + (tower.pyramid ? PYRAMID.spire : unevenTowerTop(index))
  return { ...tower, storey, height }
}

export function layOutSkyline(companies, sceneWidth, { towerBase, houseBase }) {
  const [largest, ...others] = companies.filter(({ roles_count: roles }) => roles >= TOWER_ROLES_MIN)
  const towers = largest ? [{ ...largest, pyramid: true }, ...others] : []
  const houses = companies.filter(({ roles_count: roles }) => roles < TOWER_ROLES_MIN)

  return [
    ...spread(aroundDowntown(towers), towerWidth, TOWERS, sceneWidth).map((tower, index) => ({ ...raiseTower(tower, index), base: towerBase })),
    ...spread(houses, () => HOUSES.width, HOUSES, sceneWidth).map((house, index) => ({
      ...house, house: true, storey: STOREY.max, height: HOUSES.height + unevenHouseTop(index), number: index, base: houseBase
    }))
  ]
}

export function buildingAt(buildings, x, y) {
  return buildings.findLast(({ x: left, width, base, height }) => x >= left - 1 && x <= left + width + 1 && y >= base - height - 3 && y <= base)
}
