// The fixed header (`layouts/_header`): over a dark hero it starts transparent with the white name, and turns solid
// once the page scrolls past 50px. A page with a light top renders it solid (`data-dark-hero="false"`) and it stays so
const SOLID_AFTER = 50

export default {
  connect(element) {
    if (element.dataset.darkHero === "false") return

    const update = () => { element.dataset.solid = String(window.scrollY > SOLID_AFTER) }
    update()
    window.addEventListener("scroll", update, { passive: true })
    listeners.set(element, update)
  },

  disconnect(element) {
    const update = listeners.get(element)
    if (update) window.removeEventListener("scroll", update)
  }
}

const listeners = new WeakMap()
