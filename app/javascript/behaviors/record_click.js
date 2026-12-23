export default {
  connect(element) {
    const record = () => {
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
