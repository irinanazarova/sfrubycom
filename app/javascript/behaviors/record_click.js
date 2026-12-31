export default {
  connect(element) {
    if (!element.dataset.recordClick) return

    const record = () => {
      if (document.querySelector("[data-view-only]")) return

      fetch(element.dataset.recordClick, { method: "POST", keepalive: true }).catch(() => {})
    }

    element.addEventListener("click", record)
    handlers.set(element, record)
  },

  disconnect(element) {
    element.removeEventListener("click", handlers.get(element))
  }
}

const handlers = new WeakMap()
