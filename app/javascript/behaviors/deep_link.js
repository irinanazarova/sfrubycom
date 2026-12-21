export default {
  connect(element) {
    const link = element.dataset.deepLink
    if (!link) return

    const isHash = link.startsWith("#")
    const [name, value] = link.split("=")

    const linked = () => isHash ? location.hash === link : new URLSearchParams(location.search).get(name) === value
    const write = (open) => {
      const url = new URL(location.href)
      if (isHash) url.hash = open ? link : ""
      else if (open) url.searchParams.set(name, value)
      else url.searchParams.delete(name)
      history.replaceState(history.state, "", url)
    }
    const opened = () => write(true)
    const closed = () => { if (linked()) write(false) }

    element.addEventListener("command", opened)
    element.addEventListener("invoker:open", opened)
    element.addEventListener("close", closed)
    handlers.set(element, { opened, closed })

    if (linked() && !element.open) {
      element.showModal()
      element.scrollTop = 0
    }
  },

  disconnect(element) {
    const { opened, closed } = handlers.get(element) ?? {}
    element.removeEventListener("command", opened)
    element.removeEventListener("invoker:open", opened)
    element.removeEventListener("close", closed)
  }
}

const handlers = new WeakMap()
