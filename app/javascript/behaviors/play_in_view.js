const VISIBLE_SHARE = 0.25

export default {
  connect(element) {
    if (matchMedia("(prefers-reduced-motion: reduce)").matches) {
      element.controls = true
      return
    }

    const observer = new IntersectionObserver(([entry]) => {
      if (entry.isIntersecting) {
        element.play().catch(() => { element.controls = true })
      } else {
        element.pause()
      }
    }, { threshold: VISIBLE_SHARE })
    observer.observe(element)
    observers.set(element, observer)
  },

  disconnect(element) {
    observers.get(element)?.disconnect()
    observers.delete(element)
  }
}

const observers = new WeakMap()
