const PLAY_AT_VISIBLE_RATIO = 0.25

const observers = new WeakMap()

export default {
  connect(element) {
    const showControlsInstead = () => { element.controls = true }

    if (matchMedia("(prefers-reduced-motion: reduce)").matches) {
      showControlsInstead()
      return
    }

    function playWhileOnScreen([entry]) {
      if (entry.isIntersecting) {
        element.play().catch(showControlsInstead)
      } else {
        element.pause()
      }
    }

    const observer = new IntersectionObserver(playWhileOnScreen, { threshold: PLAY_AT_VISIBLE_RATIO })
    observer.observe(element)
    observers.set(element, observer)
  },

  disconnect(element) {
    observers.get(element)?.disconnect()
    observers.delete(element)
  }
}
