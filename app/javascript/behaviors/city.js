import { visit } from "@hotwired/turbo"
import { Scene } from "city/scene"

const FRAME_MS = 100
const sanFranciscoTime = new Intl.DateTimeFormat("en-US", { timeZone: "America/Los_Angeles", hour: "numeric", minute: "2-digit" })
const clockTime = () => sanFranciscoTime.format(Date.now())
const count = (number, singular, plural) => `${number} ${number === 1 ? singular : plural}`

function describe({ company_name: name, roles_count: roles, entry_level_roles_count: entryLevel }) {
  return `${name}: ${count(roles, "open Ruby role", "open Ruby roles")}${entryLevel ? `, ${entryLevel} entry level` : ""}`
}

function write(element, text) {
  if (element.textContent !== text) element.textContent = text
}

const cleanups = new WeakMap()

export default {
  connect(element) {
    const canvas = element.querySelector("canvas")
    const panorama = element.querySelector("[data-city-panorama]")
    const crowd = element.querySelector("[data-city-crowd]")
    const caption = element.querySelector("[data-city-caption]")
    const clock = element.querySelector("[data-city-clock]")
    const scene = new Scene(canvas, JSON.parse(element.dataset.city))
    const reducedMotion = matchMedia("(prefers-reduced-motion: reduce)")
    const listeners = new AbortController()
    let named
    let namedBeforeTap
    let touching = false
    let onScreen = true

    function draw() {
      write(clock, clockTime())
      scene.draw(Date.now(), named?.building)
    }

    function tick() {
      if (!onScreen || document.hidden) return
      if (reducedMotion.matches && clock.textContent === clockTime()) return
      if (!reducedMotion.matches) scene.frame += 1
      draw()
    }

    function resize() {
      scene.resize(canvas.clientWidth, canvas.clientHeight)
      crowd.style.setProperty("--city-zoom", scene.zoom)
      panorama.tabIndex = panorama.scrollWidth > panorama.clientWidth ? 0 : -1
      draw()
    }

    function under(event) {
      const person = event.target.closest("[data-city-person]")
      if (person) return { key: person, text: person.dataset.cityPerson }

      const building = event.target === canvas && scene.buildingAt(event.offsetX, event.offsetY)
      if (building) return { key: building.company_slug, text: describe(building), building }
    }

    function name(subject) {
      if (named?.key === subject?.key) return
      named = subject
      canvas.style.cursor = subject ? "pointer" : ""
      write(caption, subject?.text ?? caption.dataset.cityCaption)
      draw()
    }

    function press(event) {
      touching = event.pointerType === "touch"
      namedBeforeTap = named
      if (touching) name(under(event))
    }

    function open(event) {
      const subject = under(event)
      const firstTap = touching && subject?.key !== namedBeforeTap?.key
      if (firstTap) event.preventDefault()
      if (firstTap || !subject?.building) return
      visit(`${element.dataset.cityJobsPath}?${new URLSearchParams({ company: subject.building.company_slug })}`)
    }

    const listen = (target, type, listener) => target.addEventListener(type, listener, { signal: listeners.signal })
    listen(panorama, "pointermove", (event) => { if (event.pointerType !== "touch") name(under(event)) })
    listen(panorama, "pointerleave", (event) => { if (event.pointerType !== "touch") name(undefined) })
    listen(panorama, "pointerdown", press)
    listen(panorama, "click", open)
    listen(document, "turbo:before-cache", () => name(undefined))

    const sizes = new ResizeObserver(resize)
    const visibility = new IntersectionObserver(([entry]) => { onScreen = entry.isIntersecting })
    const animation = setInterval(tick, FRAME_MS)
    cleanups.set(element, () => {
      listeners.abort()
      sizes.disconnect()
      visibility.disconnect()
      clearInterval(animation)
    })

    write(caption, caption.dataset.cityCaption)
    resize()
    panorama.scrollLeft = scene.downtownCssX - panorama.clientWidth / 2
    sizes.observe(canvas)
    visibility.observe(element)
  },

  disconnect(element) {
    cleanups.get(element)?.()
    cleanups.delete(element)
  }
}
