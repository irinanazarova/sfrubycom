const COPIED_SHOWN_MS = 1400

export default {
  connect(element) {
    delete element.dataset.copied

    const copy = () => {
      navigator.clipboard?.writeText(element.dataset.copy).then(() => {
        element.dataset.copied = "true"
        setTimeout(() => delete element.dataset.copied, COPIED_SHOWN_MS)
      }).catch(() => {})
    }

    element.addEventListener("click", copy)
    handlers.set(element, copy)
  },

  disconnect(element) {
    element.removeEventListener("click", handlers.get(element))
  }
}

const handlers = new WeakMap()
