const DEBOUNCE_MS = 300

export default {
  connect(form) {
    let timer = null
    const submit = () => {
      clearTimeout(timer)
      timer = setTimeout(() => form.requestSubmit(), DEBOUNCE_MS)
    }

    form.addEventListener("input", submit)
    handlers.set(form, submit)
  },

  disconnect(form) {
    form.removeEventListener("input", handlers.get(form))
  }
}

const handlers = new WeakMap()
