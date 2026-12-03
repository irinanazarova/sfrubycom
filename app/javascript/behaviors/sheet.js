// A bottom sheet (`layouts/_tab_bar`'s More sheet): a native modal <dialog> opened by an invoker button
// (`commandfor`, `command="show-modal"`), closed by Escape or a tap on the backdrop (`closedby="any"`). This adds the
// iOS gestures: drag the grab handle down to dismiss, and close before Turbo renders the next page
const DISMISS_DISTANCE = 120

export default {
  connect(element) {
    const grabber = element.querySelector("[data-sheet-grabber]")
    let startY = 0
    let distance = 0

    const start = (event) => {
      startY = event.touches[0].clientY
      distance = 0
      element.style.transition = "none"
    }
    const move = (event) => {
      distance = Math.max(0, event.touches[0].clientY - startY)
      element.style.transform = `translateY(${distance}px)`
    }
    const end = () => {
      element.style.transition = ""
      element.style.transform = ""
      if (distance > Math.min(DISMISS_DISTANCE, element.offsetHeight * 0.3)) element.close()
    }
    const closeBeforeVisit = () => element.close()

    grabber?.addEventListener("touchstart", start, { passive: true })
    grabber?.addEventListener("touchmove", move, { passive: true })
    grabber?.addEventListener("touchend", end)
    document.addEventListener("turbo:before-cache", closeBeforeVisit)
    handlers.set(element, { grabber, start, move, end, closeBeforeVisit })
  },

  disconnect(element) {
    const { grabber, start, move, end, closeBeforeVisit } = handlers.get(element) ?? {}
    grabber?.removeEventListener("touchstart", start)
    grabber?.removeEventListener("touchmove", move)
    grabber?.removeEventListener("touchend", end)
    document.removeEventListener("turbo:before-cache", closeBeforeVisit)
  }
}

const handlers = new WeakMap()
