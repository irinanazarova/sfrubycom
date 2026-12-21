export default {
  connect(element) {
    const panels = [...element.querySelectorAll("[data-tab-panel]")]
    const tabs = [...element.querySelectorAll("[data-tab]")]

    const select = (id, { scroll = false } = {}) => {
      const panel = panels.find((it) => it.id === id)
      if (!panel) return false

      panels.forEach((it) => it.toggleAttribute("data-selected", it === panel))
      tabs.forEach((it) => {
        if (it.dataset.tab === id) it.setAttribute("aria-current", "true")
        else it.removeAttribute("aria-current")
      })
      if (scroll) {
        panel.scrollIntoView({ block: "start", behavior: "smooth" })
        history.replaceState(history.state, "", `${location.pathname}${location.search}#${id}`)
      }
      return true
    }
    const panelOfDeepLink = () => {
      if (!location.hash) return null

      const dialog = document.querySelector(`dialog[data-deep-link="${CSS.escape(location.hash)}"]`)
      const invoker = dialog ? element.querySelector(`[commandfor="${CSS.escape(dialog.id)}"]`) : null
      return invoker?.closest("[data-tab-panel]")?.id
    }
    const pick = (event) => {
      const link = event.target.closest("a[data-tab], a[data-tab-next]")
      if (!link || !element.contains(link)) return

      event.preventDefault()
      select(link.dataset.tab ?? link.dataset.tabNext, { scroll: true })
    }
    const followHash = () => select(location.hash.slice(1), { scroll: true })

    select(location.hash.slice(1)) || select(panelOfDeepLink()) || select(element.dataset.tabsSelected)
    element.dataset.tabsReady = ""
    element.addEventListener("click", pick)
    window.addEventListener("hashchange", followHash)
    handlers.set(element, { pick, followHash })
  },

  disconnect(element) {
    const { pick, followHash } = handlers.get(element) ?? {}
    element.removeEventListener("click", pick)
    window.removeEventListener("hashchange", followHash)
  }
}

const handlers = new WeakMap()
