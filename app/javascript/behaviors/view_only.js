export default {
  connect(element) {
    const refuse = (event) => {
      const method = event.submitter?.getAttribute("formmethod") ?? event.target.getAttribute("method") ?? "get"
      if (method.toLowerCase() === "get" || event.target.matches("[data-allowed-in-view]")) return

      event.preventDefault()
      event.stopImmediatePropagation()
      element.querySelector("[data-view-only-refusal]").textContent = element.dataset.viewOnly
    }

    document.addEventListener("submit", refuse, true)
    handlers.set(element, refuse)
  },

  disconnect(element) {
    document.removeEventListener("submit", handlers.get(element), true)
  }
}

const handlers = new WeakMap()
