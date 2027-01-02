const handlers = new WeakMap()

export default {
  connect(element) {
    if (!element.dataset.playClip) return

    const play = (event) => {
      const opensInNewTab = event.metaKey || event.ctrlKey || event.shiftKey
      if (opensInNewTab) return
      event.preventDefault()

      const player = document.createElement("iframe")
      player.src = element.dataset.playClip
      player.title = element.dataset.clipTitle
      player.allow = "autoplay; encrypted-media; picture-in-picture"
      player.allowFullscreen = true
      player.className = element.className
      for (const { name, value } of element.attributes) {
        if (name.startsWith("data-herb-scope")) player.setAttribute(name, value)
      }
      element.replaceWith(player)
      document.addEventListener("turbo:before-cache", () => player.replaceWith(element), { once: true })
      player.focus()
    }

    element.addEventListener("click", play)
    handlers.set(element, play)
  },

  disconnect(element) {
    const play = handlers.get(element)
    if (play) element.removeEventListener("click", play)
  }
}
