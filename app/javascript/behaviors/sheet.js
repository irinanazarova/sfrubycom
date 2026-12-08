const DISMISS_AFTER_DRAG_PX = 120
const DISMISS_AFTER_DRAG_SHARE = 0.3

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
      if (distance > Math.min(DISMISS_AFTER_DRAG_PX, element.offsetHeight * DISMISS_AFTER_DRAG_SHARE)) element.close()
    }
    let samePageReplace = false
    const detectSamePageReplace = (event) => {
      samePageReplace = event.detail.action === "replace" && new URL(event.detail.url).pathname === window.location.pathname
    }
    const closeBeforeCache = () => { if (!samePageReplace) element.close() }
    let invoker = null
    const rememberInvoker = (event) => { invoker = event.source ?? event.detail?.source ?? null }
    const stopMediaAndRefocus = () => {
      element.querySelectorAll("iframe").forEach((frame) => { frame.src = frame.src })
      if (invoker && (document.activeElement === document.body || element.contains(document.activeElement))) {
        invoker.focus({ focusVisible: false })
      }
    }

    grabber?.addEventListener("touchstart", start, { passive: true })
    grabber?.addEventListener("touchmove", move, { passive: true })
    grabber?.addEventListener("touchend", end)
    document.addEventListener("turbo:visit", detectSamePageReplace)
    document.addEventListener("turbo:before-cache", closeBeforeCache)
    element.addEventListener("command", rememberInvoker)
    element.addEventListener("invoker:open", rememberInvoker)
    element.addEventListener("close", stopMediaAndRefocus)
    handlers.set(element, { grabber, start, move, end, detectSamePageReplace, closeBeforeCache, rememberInvoker, stopMediaAndRefocus })
  },

  disconnect(element) {
    const { grabber, start, move, end, detectSamePageReplace, closeBeforeCache, rememberInvoker, stopMediaAndRefocus } = handlers.get(element) ?? {}
    grabber?.removeEventListener("touchstart", start)
    grabber?.removeEventListener("touchmove", move)
    grabber?.removeEventListener("touchend", end)
    document.removeEventListener("turbo:visit", detectSamePageReplace)
    document.removeEventListener("turbo:before-cache", closeBeforeCache)
    element.removeEventListener("command", rememberInvoker)
    element.removeEventListener("invoker:open", rememberInvoker)
    element.removeEventListener("close", stopMediaAndRefocus)
  }
}

const handlers = new WeakMap()
