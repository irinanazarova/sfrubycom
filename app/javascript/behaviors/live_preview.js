export default {
  connect(element) {
    const form = element.querySelector("form")
    if (!form) return

    const show = (name, value) => {
      element.querySelectorAll(`[data-preview-of="${CSS.escape(name)}"]`).forEach((preview) => {
        preview.textContent = value.trim() || preview.dataset.placeholder || ""
      })
    }
    const update = ({ target }) => target.name && show(target.name, target.value)

    element.querySelectorAll("[data-preview-of]").forEach(({ dataset }) => {
      const field = new FormData(form).get(dataset.previewOf)
      if (field !== null) show(dataset.previewOf, field)
    })
    element.addEventListener("input", update)
    handlers.set(element, update)
  },

  disconnect(element) {
    element.removeEventListener("input", handlers.get(element))
  }
}

const handlers = new WeakMap()
