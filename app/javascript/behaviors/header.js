const SOLID_AFTER_SCROLL_PX = 50

export default {
  connect(element) {
    if (element.dataset.darkHero === "false") return

    const update = () => { element.dataset.solid = String(window.scrollY > SOLID_AFTER_SCROLL_PX) }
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
